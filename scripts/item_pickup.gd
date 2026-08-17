extends Area2D


@export_enum(
	"pistol_ammo",
	"smg_ammo",
	"rifle_ammo"
)
var item_id: String = "smg_ammo"


@export_range(
	1,
	500,
	1
)
var amount: int = 30


var player_in_range = null

var e_was_down := false


@onready var hint_label: Label = $HintLabel


var item_names := {
	"pistol_ammo": "手枪弹药",
	"smg_ammo": "冲锋枪弹药",
	"rifle_ammo": "步枪弹药"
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

		var remaining: int = int(
			player_in_range.pickup_item(
				item_id,
				amount
			)
		)


		amount = remaining


		if amount <= 0:

			queue_free()

		else:

			_update_hint()

			queue_redraw()


	e_was_down = e_down


func _on_body_entered(
	body: Node
) -> void:

	if body.has_method(
		"pickup_item"
	):

		player_in_range = body

		_update_hint()

		hint_label.visible = true


func _on_body_exited(
	body: Node
) -> void:

	if body == player_in_range:

		player_in_range = null

		hint_label.visible = false


func _update_hint() -> void:

	hint_label.text = (
		"[E] 拾取 %s ×%d"
		% [
			item_names.get(
				item_id,
				"物品"
			),
			amount
		]
	)


func _draw() -> void:

	var box_color := Color(
		0.35,
		0.82,
		0.42,
		1.0
	)


	if item_id == "rifle_ammo":

		box_color = Color(
			0.95,
			0.62,
			0.22,
			1.0
		)


	elif item_id == "pistol_ammo":

		box_color = Color(
			0.8,
			0.82,
			0.9,
			1.0
		)


	draw_rect(
		Rect2(
			Vector2(-14, -10),
			Vector2(28, 20)
		),
		box_color
	)


	draw_line(
		Vector2(-8, 0),
		Vector2(8, 0),
		Color.BLACK,
		3.0
	)
