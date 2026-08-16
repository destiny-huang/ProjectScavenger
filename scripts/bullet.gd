extends Area2D

# === EASY VALUES TO MODIFY ===
@export var speed: float = 900.0
@export var damage: int = 1
@export var lifetime: float = 1.4
@export var radius: float = 5.0

var direction: Vector2 = Vector2.RIGHT


func _ready() -> void:
	area_entered.connect(_on_area_entered)
	queue_redraw()


func _physics_process(delta: float) -> void:
	global_position += direction * speed * delta
	lifetime -= delta

	if lifetime <= 0.0:
		queue_free()


func _on_area_entered(area: Area2D) -> void:
	if area.has_method("take_damage"):
		area.take_damage(damage)
		queue_free()


func _draw() -> void:
	draw_circle(Vector2.ZERO, radius, Color(1.0, 0.82, 0.24, 1.0))
