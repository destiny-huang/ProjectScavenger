extends Node2D


const WORLD_SIZE := Vector2(1280.0, 720.0)
const GRID_SIZE := 64


@onready var game_camera: Camera2D = $GameCamera


var shake_time: float = 0.0
var shake_duration: float = 0.12
var shake_strength: float = 0.0


func _ready() -> void:
	queue_redraw()


func _process(delta: float) -> void:
	if shake_time > 0.0:
		shake_time -= delta

		var fade := clampf(
			shake_time / shake_duration,
			0.0,
			1.0
		)

		game_camera.offset = Vector2(
			randf_range(-1.0, 1.0),
			randf_range(-1.0, 1.0)
		) * shake_strength * fade

	else:
		game_camera.offset = Vector2.ZERO
		shake_strength = 0.0


func screen_shake(strength: float) -> void:
	shake_strength = maxf(
		shake_strength,
		strength
	)

	shake_time = shake_duration


func _draw() -> void:
	var grid_color := Color(
		0.11,
		0.13,
		0.18,
		1.0
	)

	var border_color := Color(
		0.22,
		0.26,
		0.34,
		1.0
	)

	for x in range(
		0,
		int(WORLD_SIZE.x) + 1,
		GRID_SIZE
	):
		draw_line(
			Vector2(x, 0),
			Vector2(x, WORLD_SIZE.y),
			grid_color,
			1.0
		)

	for y in range(
		0,
		int(WORLD_SIZE.y) + 1,
		GRID_SIZE
	):
		draw_line(
			Vector2(0, y),
			Vector2(WORLD_SIZE.x, y),
			grid_color,
			1.0
		)

	draw_rect(
		Rect2(
			Vector2.ZERO,
			WORLD_SIZE
		),
		border_color,
		false,
		3.0
	)


func _input(event: InputEvent) -> void:
	if event is InputEventKey:
		if (
			event.pressed
			and not event.echo
			and event.physical_keycode == KEY_R
		):
			var player = get_node_or_null("Player")

			# 活着时 R 交给玩家换弹。
			# 死亡以后 R 才重新开始游戏。
			if player != null and player.is_dead:
				get_tree().reload_current_scene()
