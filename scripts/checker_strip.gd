extends Control
## Taksi uslubidagi sariq-qora shashka chizig'i.

const CELL := 14.0

func _ready() -> void:
    custom_minimum_size.y = CELL * 2.0
    mouse_filter = Control.MOUSE_FILTER_IGNORE

func _draw() -> void:
    var cols := int(ceil(size.x / CELL))
    for r in 2:
        for c in cols:
            var on := (r + c) % 2 == 0
            var col := Color(1.0, 0.82, 0.0) if on else Color(0.1, 0.1, 0.1)
            draw_rect(Rect2(c * CELL, r * CELL, minf(CELL, size.x - c * CELL), CELL), col)
