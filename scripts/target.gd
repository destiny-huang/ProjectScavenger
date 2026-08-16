extends Area2D

@export var attack_damage: int = 10

@export var attack_range: float = 55.0

@export var attack_interval: float = 0.8

var attack_cooldown: float = 0.0

# === 可以直接修改体验的参数 ===

# 敌人生命值
@export var max_hp: int = 3

# 敌人的大小
@export var radius: float = 25.0

# 敌人的移动速度
@export var move_speed: float = 110.0

# 玩家进入多少距离以后，敌人开始追击
@export var detection_range: float = 320.0

# 距离玩家这么近以后停止移动
@export var stop_distance: float = 45.0


# === 游戏运行时的数据 ===

var hp: int

# 保存玩家对象
var player: Node2D

# 当前是否正在追击
var is_chasing: bool = false


func _ready() -> void:
	# 游戏开始时恢复满血
	hp = max_hp

	# 在当前场景中找到名字叫 Player 的节点
	player = get_tree().current_scene.get_node_or_null("Player")

	queue_redraw()


func _physics_process(delta: float) -> void:
	# 如果没有找到玩家，就什么都不做
	if not is_instance_valid(player):
		return
		
	if attack_cooldown > 0.0:
		attack_cooldown -= delta

	# 计算“敌人 → 玩家”的向量
	var to_player := player.global_position - global_position

	# 计算两者距离
	var distance_to_player := to_player.length()

	# 判断玩家有没有进入警戒范围
	var should_chase := distance_to_player <= detection_range

	if distance_to_player <= attack_range:
		attack_player()

	# 如果追击状态发生变化，就重新绘制敌人
	if should_chase != is_chasing:
		is_chasing = should_chase
		queue_redraw()

	# 只有正在追击，并且还没有贴到玩家身边时才移动
	if is_chasing and distance_to_player > stop_distance:
		var direction := to_player.normalized()

		global_position += direction * move_speed * delta


func take_damage(amount: int) -> void:
	hp -= amount

	if hp <= 0:
		queue_free()
	else:
		queue_redraw()


func _draw() -> void:
	# 没发现玩家：暗红色
	var body_color := Color(0.72, 0.18, 0.22, 1.0)

	# 发现玩家：亮红色
	if is_chasing:
		body_color = Color(1.0, 0.22, 0.18, 1.0)

	# 敌人身体
	draw_circle(Vector2.ZERO, radius, body_color)

	draw_circle(
		Vector2.ZERO,
		radius,
		Color(1.0, 0.72, 0.72, 1.0),
		false,
		2.0
	)

	# 血条
	var bar_width := 50.0
	var bar_height := 6.0
	var bar_pos := Vector2(-bar_width / 2.0, -38.0)

	# 血条背景
	draw_rect(
		Rect2(bar_pos, Vector2(bar_width, bar_height)),
		Color(0.18, 0.18, 0.22, 1.0),
		true
	)

	# 当前血量比例
	var hp_ratio := float(hp) / float(max_hp)

	# 当前血量
	draw_rect(
		Rect2(
			bar_pos,
			Vector2(bar_width * hp_ratio, bar_height)
		),
		Color(0.35, 0.95, 0.48, 1.0),
		true
	)

func attack_player() -> void:
	if attack_cooldown > 0.0:
		return

	if not is_instance_valid(player):
		return

	if player.has_method("take_damage"):
		player.take_damage(attack_damage)

	attack_cooldown = attack_interval
