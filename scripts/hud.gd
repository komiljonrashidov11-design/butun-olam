extends CanvasLayer
## Ekrandagi ma'lumotlar: tezlik, pul, vazifa, strelka.

var speed_label: Label
var money_label: Label
var mission_label: Label
var flash_label: Label
var arrow: Control
var _flash_tween: Tween
var _money := 0

func _ready() -> void:
    layer = 5
    money_label = _label(0.0, 0.0, 24, 16, 424, 70, HORIZONTAL_ALIGNMENT_LEFT, Color(1, 0.85, 0.2))
    speed_label = _label(1.0, 0.0, -324, 16, -24, 70, HORIZONTAL_ALIGNMENT_RIGHT, Color(1, 1, 1))
    mission_label = _label(0.5, 0.0, -300, 14, 300, 60, HORIZONTAL_ALIGNMENT_CENTER, Color(1, 1, 1))
    flash_label = _label(0.5, 0.5, -300, -130, 300, -60, HORIZONTAL_ALIGNMENT_CENTER, Color(0.5, 1, 0.5), 48)
    flash_label.modulate.a = 0.0
    arrow = Control.new()
    arrow.set_script(load("res://scripts/nav_arrow.gd"))
    arrow.mouse_filter = Control.MOUSE_FILTER_IGNORE
    arrow.anchor_left = 0.5
    arrow.anchor_right = 0.5
    arrow.offset_left = -45
    arrow.offset_right = 45
    arrow.offset_top = 66
    arrow.offset_bottom = 156
    add_child(arrow)
    set_money(0)
    set_speed(0.0)

func _label(ax: float, ay: float, l: float, t: float, r: float, b: float, align: int, col: Color, fsize := 34) -> Label:
    var lb := Label.new()
    lb.mouse_filter = Control.MOUSE_FILTER_IGNORE
    lb.anchor_left = ax
    lb.anchor_right = ax
    lb.anchor_top = ay
    lb.anchor_bottom = ay
    lb.offset_left = l
    lb.offset_top = t
    lb.offset_right = r
    lb.offset_bottom = b
    lb.horizontal_alignment = align as HorizontalAlignment
    lb.add_theme_font_size_override("font_size", fsize)
    lb.add_theme_color_override("font_color", col)
    lb.add_theme_color_override("font_outline_color", Color(0, 0, 0, 1))
    lb.add_theme_constant_override("outline_size", 8)
    add_child(lb)
    return lb

func _fmt(n: int) -> String:
    var s := str(n)
    var out := ""
    var c := 0
    for i in range(s.length() - 1, -1, -1):
        out = s[i] + out
        c += 1
        if c % 3 == 0 and i > 0:
            out = " " + out
    return out

func set_speed(kmh: float) -> void:
    speed_label.text = "%d %s" % [int(round(kmh)), Settings.t("kmh")]

func set_money(m: int) -> void:
    _money = m
    money_label.text = "%s %s" % [_fmt(m), Settings.t("som")]

func set_mission(text: String, dist: float, angle: float) -> void:
    mission_label.text = "%s: %d %s" % [text, int(dist), Settings.t("m_unit")]
    arrow.call("set_angle", angle)

func flash(text: String) -> void:
    flash_label.text = text
    flash_label.modulate.a = 1.0
    if _flash_tween:
        _flash_tween.kill()
    _flash_tween = create_tween()
    _flash_tween.tween_interval(1.6)
    _flash_tween.tween_property(flash_label, "modulate:a", 0.0, 0.6)
