extends Area2D


@export_enum(
	"pistol",
	"smg",
	"rifle"
)
var weapon_id: String = "smg"


var player_in_range = null

var e_was_down: bool = false


@onready var hint_label: Label = $HintLabel


var weapon_names := {
	"pistol": "手枪",
	"smg": "冲锋枪",
	"rifle": "步枪"
}


func _ready() -> void:
	body_entered.connect(
		_on_body_entered
	)

	body_exited.connect(
		_on_body_exited
	)

	hint_label.visible = false

	queue_redraw()


func _process(
	_delta: float
) -> void:

	var e_down := Input.is_physical_key_pressed(
		KEY_E
	)


	if (
		player_in_range != null
		and e_down
		and not e_was_down
	):
		if player_in_range.has_method(
			"pickup_item"
		):

			var remaining = (
				player_in_range.pickup_item(
					weapon_id,
					1
				)
			)

			if remaining == 0:
				queue_free()


	e_was_down = e_down


func _on_body_entered(
	body: Node
) -> void:

	if body.has_method(
		"pickup_item"
	):
		player_in_range = body

		hint_label.text = (
			"[E] 拾取 "
			+ weapon_names.get(
				weapon_id,
				"武器"
			)
		)

		hint_label.visible = true


func _on_body_exited(
	body: Node
) -> void:

	if body == player_in_range:
		player_in_range = null

		hint_label.visible = false


func _draw() -> void:
	var gun_color := Color(
		0.32,
		0.72,
		0.95,
		1.0
	)

	var gun_length := 40.0


	match weapon_id:

		"pistol":
			gun_color = Color(
				0.78,
				0.82,
				0.88,
				1.0
			)

			gun_length = 28.0

		"rifle":
			gun_color = Color(
				0.95,
				0.56,
				0.22,
				1.0
			)

			gun_length = 54.0


	# 地上的拾取范围提示
	draw_circle(
		Vector2.ZERO,
		26.0,
		Color(
			0.15,
			0.18,
			0.25,
			0.8
		)
	)


	# 枪械
	draw_rect(
		Rect2(
			Vector2(
				-gun_length / 2.0,
				-5.0
			),
			Vector2(
				gun_length,
				10.0
			)
		),
		gun_color
	)


	# 握把
	draw_rect(
		Rect2(
			Vector2(
				-4.0,
				5.0
			),
			Vector2(
				8.0,
				12.0
			)
		),
		gun_color.darkened(
			0.3
		)
	)
	
	
