extends RefCounted
## Menyu uchun umumiy uslub: qora/oq/sariq tugmalar, slayderlar, animatsiya.

const YELLOW := Color(1.0, 0.82, 0.0)
static var _font: FontVariation

static func bold() -> FontVariation:
    if _font == null:
        _font = FontVariation.new()
        _font.base_font = ThemeDB.fallback_font
        _font.variation_embolden = 0.9
    return _font

static func box(bg: Color, border: Color = Color(0, 0, 0, 0), bw: int = 0, radius: int = 20) -> StyleBoxFlat:
    var s := StyleBoxFlat.new()
    s.bg_color = bg
    s.border_color = border
    s.set_border_width_all(bw)
    s.set_corner_radius_all(radius)
    s.anti_aliasing = true
    return s

static func style_button(b: Button, primary: bool) -> void:
    var n: StyleBoxFlat
    var h: StyleBoxFlat
    var p: StyleBoxFlat
    if primary:
        n = box(YELLOW, Color(1, 0.95, 0.5), 2, 22)
        h = box(Color(1.0, 0.89, 0.3), Color(1, 1, 0.7), 2, 22)
        p = box(Color(0.85, 0.68, 0.0), Color(1, 0.95, 0.5), 2, 22)
        b.add_theme_color_override("font_color", Color(0.05, 0.05, 0.05))
        b.add_theme_color_override("font_hover_color", Color(0.05, 0.05, 0.05))
        b.add_theme_color_override("font_pressed_color", Color(0.05, 0.05, 0.05))
    else:
        n = box(Color(0.07, 0.07, 0.08, 0.88), YELLOW, 3, 22)
        h = box(Color(0.16, 0.15, 0.08, 0.95), YELLOW, 3, 22)
        p = box(Color(0.3, 0.26, 0.05, 0.95), YELLOW, 3, 22)
        b.add_theme_color_override("font_color", Color(1, 1, 1))
        b.add_theme_color_override("font_hover_color", Color(1, 1, 1))
        b.add_theme_color_override("font_pressed_color", Color(1, 0.9, 0.4))
    for s in [n, h, p]:
        s.shadow_color = Color(0, 0, 0, 0.5)
        s.shadow_size = 10
        s.shadow_offset = Vector2(0, 4)
        s.content_margin_left = 24
        s.content_margin_right = 24
    b.add_theme_stylebox_override("normal", n)
    b.add_theme_stylebox_override("hover", h)
    b.add_theme_stylebox_override("pressed", p)
    b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())

static func _scale_to(b: Control, s: float, d: float, bounce: bool = false) -> void:
    if not b.is_inside_tree():
        return
    if b.has_meta("tw"):
        var old: Tween = b.get_meta("tw")
        if old and old.is_valid():
            old.kill()
    var tw := b.create_tween()
    if bounce:
        tw.set_trans(Tween.TRANS_BACK)
        tw.set_ease(Tween.EASE_OUT)
    tw.tween_property(b, "scale", Vector2.ONE * s, d)
    b.set_meta("tw", tw)

static func make_button(text: String, primary: bool, fsize: int, min_h: float) -> Button:
    var b := Button.new()
    b.text = text
    b.custom_minimum_size = Vector2(0, min_h)
    b.focus_mode = Control.FOCUS_NONE
    b.add_theme_font_override("font", bold())
    b.add_theme_font_size_override("font_size", fsize)
    style_button(b, primary)
    b.resized.connect(func(): b.pivot_offset = b.size * 0.5)
    b.button_down.connect(func(): _scale_to(b, 0.94, 0.07))
    b.button_up.connect(func(): _scale_to(b, 1.0, 0.2, true))
    b.mouse_entered.connect(func(): _scale_to(b, 1.03, 0.12))
    b.mouse_exited.connect(func(): _scale_to(b, 1.0, 0.12))
    b.pressed.connect(func(): Settings.play_click())
    return b

static func make_label(text: String, fsize: int, color: Color = Color(1, 1, 1), use_bold: bool = true) -> Label:
    var l := Label.new()
    l.text = text
    l.add_theme_font_size_override("font_size", fsize)
    l.add_theme_color_override("font_color", color)
    if use_bold:
        l.add_theme_font_override("font", bold())
    l.mouse_filter = Control.MOUSE_FILTER_IGNORE
    return l

static func circle_texture(d: int, col: Color) -> ImageTexture:
    var img := Image.create(d, d, false, Image.FORMAT_RGBA8)
    var c := Vector2(d, d) * 0.5
    var r := d * 0.5 - 1.0
    for y in d:
        for x in d:
            var dist := Vector2(x + 0.5, y + 0.5).distance_to(c)
            var a := clampf(r - dist + 0.5, 0.0, 1.0)
            var inner := clampf((r - 7.0) - dist + 0.5, 0.0, 1.0)
            var cc := col.lerp(Color(0.05, 0.05, 0.05), inner * 0.0)
            img.set_pixel(x, y, Color(cc.r, cc.g, cc.b, a))
    return ImageTexture.create_from_image(img)

static func make_slider(minv: float, maxv: float, val: float) -> HSlider:
    var s := HSlider.new()
    s.min_value = minv
    s.max_value = maxv
    s.step = 0.01
    s.value = val
    s.custom_minimum_size = Vector2(260, 44)
    s.focus_mode = Control.FOCUS_NONE
    var track := box(Color(0.22, 0.22, 0.24), Color(0, 0, 0, 0), 0, 8)
    track.content_margin_top = 7
    track.content_margin_bottom = 7
    var fill := box(YELLOW, Color(0, 0, 0, 0), 0, 8)
    fill.content_margin_top = 7
    fill.content_margin_bottom = 7
    s.add_theme_stylebox_override("slider", track)
    s.add_theme_stylebox_override("grabber_area", fill)
    s.add_theme_stylebox_override("grabber_area_highlight", fill)
    var g := circle_texture(44, YELLOW)
    var g2 := circle_texture(44, Color(1, 0.92, 0.4))
    s.add_theme_icon_override("grabber", g)
    s.add_theme_icon_override("grabber_highlight", g2)
    s.add_theme_icon_override("grabber_disabled", g)
    return s
