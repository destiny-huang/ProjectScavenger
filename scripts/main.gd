extends Node2D

const WORLD_SIZE := Vector2(1280.0, 720.0)
const GRID_SIZE := 64


func _ready() -> void:
    queue_redraw()


func _draw() -> void:
    # A simple grid so movement is easier to see. No art assets are required.
    var grid_color := Color(0.11, 0.13, 0.18, 1.0)
    var border_color := Color(0.22, 0.26, 0.34, 1.0)

    for x in range(0, int(WORLD_SIZE.x) + 1, GRID_SIZE):
        draw_line(Vector2(x, 0), Vector2(x, WORLD_SIZE.y), grid_color, 1.0)

    for y in range(0, int(WORLD_SIZE.y) + 1, GRID_SIZE):
        draw_line(Vector2(0, y), Vector2(WORLD_SIZE.x, y), grid_color, 1.0)

    draw_rect(Rect2(Vector2.ZERO, WORLD_SIZE), border_color, false, 3.0)


func _input(event: InputEvent) -> void:
    if event is InputEventKey:
        if event.pressed and not event.echo and event.physical_keycode == KEY_R:
            get_tree().reload_current_scene()
