extends CanvasLayer

@onready var health_bar: ProgressBar = $HealthBar
@onready var health_label: Label = $HealthLabel

var player


func _ready() -> void:
	player = get_parent().get_node("Player")

	player.health_changed.connect(_on_health_changed)

	_on_health_changed(player.hp, player.max_hp)


func _on_health_changed(current_hp: int, maximum_hp: int) -> void:
	health_bar.max_value = maximum_hp
	health_bar.value = current_hp

	health_label.text = "HP %d / %d" % [
		current_hp,
		maximum_hp
	]
