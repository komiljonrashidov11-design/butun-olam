extends CanvasLayer
## Android uchun ekrandagi tugmalar: gaz, tormoz, chap, o'ng.
## TouchScreenButton ishlatiladi — multi-touch (bir vaqtda gaz + burilish) ishlaydi
## va main.gd dagi "accelerate/brake/steer_left/steer_right" actionlarini bosadi,
## shuning uchun klaviatura bilan bir xil yo'ldan o'tadi.

@export var always_visible := true   ## false bo'lsa faqat sensorli ekranda ko'rinadi
@export var button_size := 150.0
@export var margin := 36.0

var _buttons: Array[TouchScreenButton] = []   # [left, right, brake, gas]

func _ready() -> void:
    layer = 10
    button_size = 150.0 * Settings.button_scale
    margin = 36.0 * Settings.button_scale
    var specs := [
        ["steer_left", 180.0],   # strelka yo'nalishi (gradus): 180 = chapga
        ["steer_right", 0.0],
        ["brake", 90.0],         # pastga
        ["accelerate", -90.0],   # yuqoriga
    ]
    for s in specs:
        var b := _make_button(s[0], s[1])
        add_child(b)
        b.modulate.a = Settings.button_opacity
        _buttons.append(b)
    get_viewport().size_changed.connect(_layout)
    _layout()

func _layout() -> void:
    var vp := get_viewport().get_visible_rect().size
    var s := button_size
    var y := vp.y - margin - s
    _buttons[0].position = Vector2(margin, y)                       # chap
    _buttons[1].position = Vector2(margin + s + 24.0, y)            # o'ng
    _buttons[2].position = Vector2(vp.x - margin - 2.0 * s - 24.0, y)  # tormoz
    _buttons[3].position = Vector2(vp.x - margin - s, y)            # gaz

func _make_button(action: String, angle_deg: float) -> TouchScreenButton:
    var b := TouchScreenButton.new()
    b.action = action
    b.passby_press = true            # barmoqni tugmalar orasida siljitsa ham ishlaydi
    b.texture_normal = _make_texture(angle_deg, false)
    b.texture_pressed = _make_texture(angle_deg, true)
    var rect := RectangleShape2D.new()
    rect.size = Vector2(button_size, button_size)
    b.shape = rect
    b.shape_centered = false         # pozitsiya = tugmaning chap-yuqori burchagi
    if not always_visible:
        b.visibility_mode = TouchScreenButton.VISIBILITY_TOUCHSCREEN_ONLY
    return b

func _make_texture(angle_deg: float, pressed: bool) -> ImageTexture:
    var n := int(button_size)
    var img := Image.create(n, n, false, Image.FORMAT_RGBA8)
    var c := Vector2(n, n) * 0.5
    var r := n * 0.5 - 2.0
    var bg := Color(1, 1, 1, 0.55 if pressed else 0.28)
    var fg := Color(0, 0, 0, 0.8)
    var dir := Vector2.RIGHT.rotated(deg_to_rad(angle_deg))
    var side := dir.orthogonal()
    var tip := dir * r * 0.55
    var back_a := -dir * r * 0.35 + side * r * 0.5
    var back_b := -dir * r * 0.35 - side * r * 0.5
    for y in n:
        for x in n:
            var p := Vector2(x, y) - c
            if p.length() <= r:
                img.set_pixel(x, y, fg if _in_triangle(p, tip, back_a, back_b) else bg)
    return ImageTexture.create_from_image(img)

func _in_triangle(p: Vector2, a: Vector2, b: Vector2, c: Vector2) -> bool:
    var d1 := (p - b).cross(a - b)
    var d2 := (p - c).cross(b - c)
    var d3 := (p - a).cross(c - a)
    var neg := d1 < 0.0 or d2 < 0.0 or d3 < 0.0
    var pos := d1 > 0.0 or d2 > 0.0 or d3 > 0.0
    return not (neg and pos)
