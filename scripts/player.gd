extends CharacterBody2D

@export var max_hp: int = 100

var hp: int
var is_dead: bool = false

signal health_changed(current_hp: int, maximum_hp: int)
signal player_died

# === EASY VALUES TO MODIFY ===
@export var move_speed: float = 300.0
@export var fire_interval: float = 0.01
@export var player_radius: float = 20.0

const BULLET_SCENE := preload("res://bullet.tscn")
const WORLD_SIZE := Vector2(1280.0, 720.0)

var fire_cooldown: float = 0.0


func _ready() -> void:
	hp = max_hp
	health_changed.emit(hp, max_hp)
	queue_redraw()


func _physics_process(delta: float) -> void:
	if is_dead:
		velocity = Vector2.ZERO
		return
	
	fire_cooldown = maxf(0.0, fire_cooldown - delta)

	# Physical keys are recommended for game movement, so WASD works
	# by key position even on different keyboard layouts.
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
	velocity = direction * move_speed
	move_and_slide()

	# Keep the player inside the starter arena.
	global_position.x = clampf(global_position.x, player_radius, WORLD_SIZE.x - player_radius)
	global_position.y = clampf(global_position.y, player_radius, WORLD_SIZE.y - player_radius)

	# The player's local +X axis points toward the mouse.
	look_at(get_global_mouse_position())

	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and fire_cooldown <= 0.0:
		shoot()
		fire_cooldown = fire_interval


func shoot() -> void:
	if is_dead:
		return
	
	var bullet = BULLET_SCENE.instantiate()
	get_tree().current_scene.add_child(bullet)

	var shoot_direction := Vector2.RIGHT.rotated(global_rotation)
	bullet.global_position = global_position + shoot_direction * 34.0
	bullet.direction = shoot_direction


func _draw() -> void:
	# Player body.
	draw_circle(Vector2.ZERO, player_radius, Color(0.18, 0.76, 0.95, 1.0))
	draw_circle(Vector2.ZERO, player_radius, Color(0.75, 0.95, 1.0, 1.0), false, 2.0)

	# Gun/aim direction. Local +X points toward the mouse because of look_at().
	draw_line(Vector2(10, 0), Vector2(36, 0), Color(0.9, 0.95, 1.0, 1.0), 7.0)
	draw_circle(Vector2(36, 0), 4.0, Color(1.0, 0.86, 0.3, 1.0))
	

func take_damage(amount: int) -> void:
	if is_dead:
		return

	hp -= amount

	if hp < 0:
		hp = 0

	print("玩家受到伤害：", amount, "，剩余 HP：", hp)

	health_changed.emit(hp, max_hp)

	if hp <= 0:
		die()
		
func die() -> void:
	if is_dead:
		return

	is_dead = true
	velocity = Vector2.ZERO

	print("玩家死亡")

	player_died.emit()
