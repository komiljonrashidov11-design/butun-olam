extends Control
## Manzil tomonga qaragan sariq strelka.

var angle := 0.0

func set_angle(a: float) -> void:
    angle = a
    queue_redraw()

func _draw() -> void:
    draw_set_transform(size * 0.5, angle, Vector2.ONE)
    draw_circle(Vector2.ZERO, 40.0, Color(0, 0, 0, 0.35))
    draw_colored_polygon(PackedVector2Array([Vector2(0, -32), Vector2(22, 22), Vector2(0, 10), Vector2(-22, 22)]), Color(1.0, 0.85, 0.1))
