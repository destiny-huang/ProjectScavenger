extends CharacterBody2D


@export var max_hp: int = 100
@export var move_speed: float = 300.0
@export var player_radius: float = 20.0

@onready var inventory: InventorySystem = $Inventory

const BULLET_SCENE := preload(
	"res://bullet.tscn"
)

const WORLD_SIZE := Vector2(
	1280.0,
	720.0
)


signal health_changed(
	current_hp: int,
	maximum_hp: int
)

signal player_died

signal ammo_changed(
	current_ammo: int,
	magazine_size: int
)

signal weapon_changed(
	display_name: String
)


var hp: int
var is_dead: bool = false

var weapon_magazines := {
	"pistol": 0,
	"smg": 0,
	"rifle": 0
}

# ==================================================
# 武器数据库
# ==================================================

var weapon_presets: Dictionary = {

	"pistol": {
		"name": "手枪",
		"ammo_id": "pistol_ammo",

		"fire_interval": 0.28,
		"magazine_size": 12,
		"reload_time": 1.0,

		"bullet_speed": 1100.0,
		"damage": 2,

		"recoil_force": 120.0,
		"recoil_recovery": 900.0,

		"move_slow_multiplier": 0.82,
		"move_slow_duration": 0.06,

		"screen_shake": 1.5,

		"automatic": false,

		"barrel_length": 28.0,
		"gun_color": Color(
			0.78,
			0.82,
			0.88,
			1.0
		)
	},

	"smg": {
		"name": "冲锋枪",
		"ammo_id": "smg_ammo",

		"fire_interval": 0.07,
		"magazine_size": 30,
		"reload_time": 1.3,

		"bullet_speed": 950.0,
		"damage": 1,

		"recoil_force": 75.0,
		"recoil_recovery": 850.0,

		"move_slow_multiplier": 0.88,
		"move_slow_duration": 0.04,

		"screen_shake": 2.5,

		"automatic": true,

		"barrel_length": 40.0,
		"gun_color": Color(
			0.32,
			0.72,
			0.95,
			1.0
		)
	},

	"rifle": {
		"name": "步枪",
		"ammo_id": "rifle_ammo",

		"fire_interval": 0.14,
		"magazine_size": 20,
		"reload_time": 1.7,

		"bullet_speed": 1300.0,
		"damage": 3,

		"recoil_force": 230.0,
		"recoil_recovery": 950.0,

		"move_slow_multiplier": 0.62,
		"move_slow_duration": 0.12,

		"screen_shake": 5.0,

		"automatic": true,

		"barrel_length": 54.0,
		"gun_color": Color(
			0.95,
			0.56,
			0.22,
			1.0
		)
	}
}


# ==================================================
# 当前武器状态
# ==================================================

var weapon_id: String = "pistol"

var weapon: Dictionary = {}

var current_ammo: int = 0

var fire_cooldown: float = 0.0

var is_reloading: bool = false

var reload_timer: float = 0.0


# ==================================================
# 手感相关
# ==================================================

var recoil_velocity := Vector2.ZERO

var move_slow_timer: float = 0.0

var trigger_was_down: bool = false

var reload_key_was_down: bool = false


func _ready() -> void:
	hp = max_hp

	# 初始给玩家一把空手枪
	inventory.add_item(
		"pistol",
		1
	)

	inventory.select_slot(0)

	equip_weapon(
		"pistol"
	)

	health_changed.emit(
		hp,
		max_hp
	)

	queue_redraw()


func _physics_process(delta: float) -> void:
	if is_dead:
		velocity = Vector2.ZERO
		return


	# ----------------------------------------------
	# 计时器
	# ----------------------------------------------

	fire_cooldown = maxf(
		0.0,
		fire_cooldown - delta
	)

	move_slow_timer = maxf(
		0.0,
		move_slow_timer - delta
	)


	# ----------------------------------------------
	# 换弹
	# ----------------------------------------------

	if is_reloading:
		reload_timer -= delta

		if reload_timer <= 0.0:
			finish_reload()


	var reload_down := Input.is_physical_key_pressed(
		KEY_R
	)

	if (
		reload_down
		and not reload_key_was_down
	):
		start_reload()

	reload_key_was_down = reload_down


	# ----------------------------------------------
	# 移动
	# ----------------------------------------------

	var direction := Vector2.ZERO

	if Input.is_physical_key_pressed(KEY_A):
		direction.x -= 1.0

	if Input.is_physical_key_pressed(KEY_D):
		direction.x += 1.0

	if Input.is_physical_key_pressed(KEY_W):
		direction.y -= 1.0

	if Input.is_physical_key_pressed(KEY_S):
		direction.y += 1.0


	direction = direction.normalized()


	var current_move_speed := move_speed

	if move_slow_timer > 0.0:
		current_move_speed *= float(
			weapon["move_slow_multiplier"]
		)


	# 后坐力逐渐衰减
	recoil_velocity = recoil_velocity.move_toward(
		Vector2.ZERO,
		float(
			weapon["recoil_recovery"]
		) * delta
	)


	velocity = (
		direction * current_move_speed
		+ recoil_velocity
	)

	move_and_slide()


	# ----------------------------------------------
	# 限制活动区域
	# ----------------------------------------------

	global_position.x = clampf(
		global_position.x,
		player_radius,
		WORLD_SIZE.x - player_radius
	)

	global_position.y = clampf(
		global_position.y,
		player_radius,
		WORLD_SIZE.y - player_radius
	)


	# ----------------------------------------------
	# 瞄准
	# ----------------------------------------------

	look_at(
		get_global_mouse_position()
	)


	# ----------------------------------------------
	# 扳机
	# ----------------------------------------------

	var trigger_down := Input.is_mouse_button_pressed(
		MOUSE_BUTTON_LEFT
	)


	var wants_to_fire := false

	if bool(weapon["automatic"]):
		wants_to_fire = trigger_down
	else:
		wants_to_fire = (
			trigger_down
			and not trigger_was_down
		)


	if (
		wants_to_fire
		and fire_cooldown <= 0.0
		and not is_reloading
	):
		shoot()


	trigger_was_down = trigger_down


func shoot() -> void:
	if is_dead:
		return

	var ammo_id := str(
		weapon["ammo_id"]
	)


	if current_ammo <= 0:
		start_reload()
		return


	if inventory.get_total_count(
		ammo_id
	) <= 0:

		current_ammo = 0

		weapon_magazines[
			weapon_id
		] = 0

		ammo_changed.emit(
			current_ammo,
			int(
				weapon["magazine_size"]
			)
		)

		print("咔哒——没有弹药")

		return


	var bullet = BULLET_SCENE.instantiate()

	get_tree().current_scene.add_child(
		bullet
	)


	var shoot_direction := Vector2.RIGHT.rotated(
		global_rotation
	)


	bullet.global_position = (
		global_position
		+ shoot_direction * (
			float(
				weapon["barrel_length"]
			) + 8.0
		)
	)

	bullet.direction = shoot_direction

	bullet.speed = float(
		weapon["bullet_speed"]
	)

	bullet.damage = int(
		weapon["damage"]
	)


	# ----------------------------------------------
	# 消耗弹药
	# ----------------------------------------------

	var removed := inventory.remove_item(
		ammo_id,
		1
	)


	if removed <= 0:
		return


	current_ammo -= 1

	weapon_magazines[
		weapon_id
	] = current_ammo

	ammo_changed.emit(
		current_ammo,
		int(
			weapon["magazine_size"]
		)
	)


	fire_cooldown = float(
		weapon["fire_interval"]
	)


	# ----------------------------------------------
	# 后坐力
	# ----------------------------------------------

	recoil_velocity -= (
		shoot_direction
		* float(
			weapon["recoil_force"]
		)
	)


	# ----------------------------------------------
	# 开火瞬间减速
	# ----------------------------------------------

	move_slow_timer = float(
		weapon["move_slow_duration"]
	)


	# ----------------------------------------------
	# 屏幕震动
	# ----------------------------------------------

	var main = get_parent()

	if main.has_method("screen_shake"):
		main.screen_shake(
			float(
				weapon["screen_shake"]
			)
		)


func start_reload() -> void:

	if is_reloading:
		return

	if weapon.is_empty():
		return


	var magazine_size := int(
		weapon["magazine_size"]
	)

	if current_ammo >= magazine_size:
		return


	var ammo_id := str(
		weapon["ammo_id"]
	)


	var available := inventory.get_total_count(
		ammo_id
	)


	if available <= 0:
		print(
			"没有 ",
			weapon["name"],
			" 对应弹药"
		)

		return


	is_reloading = true

	reload_timer = float(
		weapon["reload_time"]
	)


	print(
		"开始换弹：",
		weapon["name"]
	)

func finish_reload() -> void:

	is_reloading = false


	var ammo_id := str(
		weapon["ammo_id"]
	)


	var available := inventory.get_total_count(
		ammo_id
	)


	current_ammo = mini(
		int(
			weapon["magazine_size"]
		),
		available
	)


	weapon_magazines[
		weapon_id
	] = current_ammo


	ammo_changed.emit(
		current_ammo,
		int(
			weapon["magazine_size"]
		)
	)


	print(
		"换弹完成：",
		weapon["name"]
	)


func equip_weapon(
	new_weapon_id: String
) -> void:

	if not weapon_presets.has(
		new_weapon_id
	):
		return


	weapon_id = new_weapon_id

	weapon = weapon_presets[
		new_weapon_id
	]


	current_ammo = int(
		weapon_magazines.get(
			new_weapon_id,
			0
		)
	)


	is_reloading = false
	reload_timer = 0.0


	weapon_changed.emit(
		str(
			weapon["name"]
		)
	)


	ammo_changed.emit(
		current_ammo,
		int(
			weapon["magazine_size"]
		)
	)


	print(
		"装备武器：",
		weapon["name"]
	)


	queue_redraw()


func get_weapon_display_name() -> String:
	return str(
		weapon["name"]
	)


func get_magazine_size() -> int:
	return int(
		weapon["magazine_size"]
	)


func _draw() -> void:
	# 玩家身体
	draw_circle(
		Vector2.ZERO,
		player_radius,
		Color(
			0.18,
			0.76,
			0.95,
			1.0
		)
	)

	draw_circle(
		Vector2.ZERO,
		player_radius,
		Color(
			0.75,
			0.95,
			1.0,
			1.0
		),
		false,
		2.0
	)


	if weapon.is_empty():
		return


	var barrel_length: float = float(
		weapon["barrel_length"]
	)

	var gun_color: Color = weapon[
		"gun_color"
	]


	# 枪身
	draw_rect(
		Rect2(
			Vector2(
				8.0,
				-5.0
			),
			Vector2(
				barrel_length,
				10.0
			)
		),
		gun_color
	)


	# 握把
	draw_rect(
		Rect2(
			Vector2(
				14.0,
				5.0
			),
			Vector2(
				8.0,
				11.0
			)
		),
		gun_color.darkened(
			0.3
		)
	)


	# 步枪 / 冲锋枪增加枪托
	if weapon_id != "pistol":
		draw_rect(
			Rect2(
				Vector2(
					1.0,
					-7.0
				),
				Vector2(
					15.0,
					14.0
				)
			),
			gun_color.darkened(
				0.25
			)
		)


	# 枪口
	draw_circle(
		Vector2(
			8.0 + barrel_length,
			0.0
		),
		3.5,
		Color(
			1.0,
			0.82,
			0.22,
			1.0
		)
	)


func take_damage(
	amount: int
) -> void:

	if is_dead:
		return


	hp -= amount

	if hp < 0:
		hp = 0


	print(
		"玩家受到伤害：",
		amount,
		"，剩余 HP：",
		hp
	)


	health_changed.emit(
		hp,
		max_hp
	)


	if hp <= 0:
		die()


func die() -> void:
	if is_dead:
		return


	is_dead = true

	velocity = Vector2.ZERO


	print(
		"玩家死亡"
	)


	player_died.emit()

func _unhandled_input(
	event: InputEvent
) -> void:

	if not (
		event is InputEventKey
	):
		return

	if not event.pressed:
		return

	if event.echo:
		return


	var slot_index := -1


	match event.physical_keycode:

		KEY_1:
			slot_index = 0

		KEY_2:
			slot_index = 1

		KEY_3:
			slot_index = 2

		KEY_4:
			slot_index = 3

		KEY_5:
			slot_index = 4

		KEY_6:
			slot_index = 5

		KEY_7:
			slot_index = 6

		KEY_8:
			slot_index = 7


	if slot_index == -1:
		return


	inventory.select_slot(
		slot_index
	)


	var slot: Dictionary = inventory.get_slot(
		slot_index
	)


	var item_id := str(
		slot["item_id"]
	)


	if item_id == "":
		return


	if inventory.get_item_type(
		item_id
	) == "weapon":

		equip_weapon(
			item_id
		)

func pickup_item(
	item_id: String,
	amount: int
) -> int:

	return inventory.add_item(
		item_id,
		amount
	)
