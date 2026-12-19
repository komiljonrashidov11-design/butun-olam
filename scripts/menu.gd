extends Control
## PITNAK TAXI UZBEKISTAN — bosh menyu.

const UIKit := preload("res://scripts/ui_kit.gd")
const Showcase := preload("res://scripts/menu_scene3d.gd")
const Checker := preload("res://scripts/checker_strip.gd")
const YELLOW := Color(1.0, 0.82, 0.0)
const GAME_SCENE := "res://scenes/main.tscn"

var _labels: Array = []          # [Control, Callable] — til o'zgarganda yangilanadi
var _col: Control
var _start_btn: Button
var _buttons: Array = []
var _modal: Control = null
var _fade: ColorRect
var _loading: Label
var _lang_buttons := {}
var _busy := false

func _ready() -> void:
    set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    _build_background()
    _build_column()
    _build_version()
    _build_fade()
    _refresh_texts()
    _intro()
    if not Settings.language_chosen:
        _open_language(true)

# ---------- yordamchilar ----------
func _reg(node: Control, getter: Callable) -> void:
    _labels.append([node, getter])

func _refresh_texts() -> void:
    var alive: Array = []
    for e in _labels:
        if is_instance_valid(e[0]):
            e[0].text = e[1].call()
            alive.append(e)
    _labels = alive

func _vp() -> Vector2:
    return get_viewport_rect().size

# ---------- fon ----------
func _build_background() -> void:
    var svc := SubViewportContainer.new()
    svc.stretch = true
    svc.mouse_filter = Control.MOUSE_FILTER_IGNORE
    add_child(svc)
    svc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    var sv := SubViewport.new()
    sv.own_world_3d = true
    sv.size = Vector2i(1280, 720)
    svc.add_child(sv)
    sv.add_child(Showcase.new())
    var grad := Gradient.new()
    grad.colors = PackedColorArray([Color(0, 0, 0, 0.93), Color(0, 0, 0, 0.0)])
    grad.offsets = PackedFloat32Array([0.0, 1.0])
    var gt := GradientTexture2D.new()
    gt.gradient = grad
    gt.fill_from = Vector2(0, 0)
    gt.fill_to = Vector2(1, 0)
    gt.width = 256
    gt.height = 8
    var tr := TextureRect.new()
    tr.texture = gt
    tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    tr.stretch_mode = TextureRect.STRETCH_SCALE
    tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
    tr.anchor_right = 0.6
    tr.anchor_bottom = 1.0
    add_child(tr)

# ---------- chap ustun: logotip va tugmalar ----------
func _build_column() -> void:
    _col = VBoxContainer.new()
    _col.anchor_left = 0.0
    _col.anchor_right = 0.0
    _col.anchor_top = 0.0
    _col.anchor_bottom = 1.0
    _col.offset_left = 64.0
    _col.offset_right = 64.0 + 520.0
    _col.offset_top = 28.0
    _col.offset_bottom = -28.0
    _col.alignment = BoxContainer.ALIGNMENT_CENTER
    _col.add_theme_constant_override("separation", 12)
    add_child(_col)

    # logotip
    var logo := VBoxContainer.new()
    logo.add_theme_constant_override("separation", -10)
    _col.add_child(logo)
    var l1 := UIKit.make_label("PITNAK", 100)
    logo.add_child(l1)
    var row := HBoxContainer.new()
    row.add_theme_constant_override("separation", 18)
    logo.add_child(row)
    var badge := PanelContainer.new()
    badge.add_theme_stylebox_override("panel", UIKit.box(YELLOW, Color(0, 0, 0, 0), 0, 14))
    row.add_child(badge)
    var mg := MarginContainer.new()
    mg.add_theme_constant_override("margin_left", 22)
    mg.add_theme_constant_override("margin_right", 22)
    mg.add_theme_constant_override("margin_top", 2)
    mg.add_theme_constant_override("margin_bottom", 2)
    badge.add_child(mg)
    mg.add_child(UIKit.make_label("TAXI", 60, Color(0.05, 0.05, 0.05)))
    var uz := UIKit.make_label("UZBEKISTAN", 32)
    var fv := FontVariation.new()
    fv.base_font = UIKit.bold()
    fv.spacing_glyph = 6
    uz.add_theme_font_override("font", fv)
    uz.size_flags_vertical = Control.SIZE_SHRINK_CENTER
    row.add_child(uz)

    var strip := Control.new()
    strip.set_script(Checker)
    strip.custom_minimum_size = Vector2(0, 28)
    _col.add_child(strip)

    var sp := Control.new()
    sp.custom_minimum_size = Vector2(0, 4)
    _col.add_child(sp)

    _start_btn = UIKit.make_button("", true, 52, 104)
    _col.add_child(_start_btn)
    _reg(_start_btn, func(): return Settings.t("start"))
    _start_btn.pressed.connect(_start_game)

    var set_btn := UIKit.make_button("", false, 36, 76)
    _col.add_child(set_btn)
    _reg(set_btn, func(): return Settings.t("settings"))
    set_btn.pressed.connect(_open_settings)

    var lang_btn := UIKit.make_button("", false, 36, 76)
    _col.add_child(lang_btn)
    _reg(lang_btn, func(): return "%s: %s" % [Settings.t("language"), Settings.LANG_NATIVE[Settings.language]])
    lang_btn.pressed.connect(func(): _open_language(false))

    var quit_btn := UIKit.make_button("", false, 28, 58)
    _col.add_child(quit_btn)
    _reg(quit_btn, func(): return Settings.t("quit"))
    quit_btn.pressed.connect(func(): get_tree().quit())

    _buttons = [_start_btn, set_btn, lang_btn, quit_btn]

func _build_version() -> void:
    var v := UIKit.make_label("PITNAK TAXI  v0.4", 22, Color(1, 1, 1, 0.45), false)
    v.anchor_left = 1.0
    v.anchor_right = 1.0
    v.anchor_top = 1.0
    v.anchor_bottom = 1.0
    v.offset_left = -330.0
    v.offset_right = -24.0
    v.offset_top = -44.0
    v.offset_bottom = -10.0
    v.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
    add_child(v)

func _build_fade() -> void:
    _fade = ColorRect.new()
    _fade.color = Color(0, 0, 0, 1)
    _fade.modulate.a = 0.0
    _fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
    add_child(_fade)
    _fade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    _loading = UIKit.make_label("", 48, YELLOW)
    _loading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    _loading.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    _loading.visible = false
    _fade.add_child(_loading)
    _loading.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

# ---------- animatsiyalar ----------
func _intro() -> void:
    _col.modulate.a = 0.0
    _col.offset_left = 64.0 - 140.0
    _col.offset_right = 64.0 + 520.0 - 140.0
    var tw := create_tween().set_parallel(true)
    tw.set_trans(Tween.TRANS_CUBIC)
    tw.set_ease(Tween.EASE_OUT)
    tw.tween_property(_col, "modulate:a", 1.0, 0.5)
    tw.tween_property(_col, "offset_left", 64.0, 0.6)
    tw.tween_property(_col, "offset_right", 64.0 + 520.0, 0.6)
    tw.chain().tween_callback(_start_pulse)

func _start_pulse() -> void:
    var tw := _start_btn.create_tween().set_loops()
    tw.set_trans(Tween.TRANS_SINE)
    tw.tween_property(_start_btn, "modulate", Color(1.14, 1.14, 0.95), 0.9)
    tw.tween_property(_start_btn, "modulate", Color(1, 1, 1), 0.9)

# ---------- o'yinni boshlash ----------
func _start_game() -> void:
    if _busy:
        return
    _busy = true
    Settings.save()
    _fade.mouse_filter = Control.MOUSE_FILTER_STOP
    var tw := create_tween()
    tw.tween_property(_fade, "modulate:a", 1.0, 0.35)
    await tw.finished
    _loading.text = Settings.t("loading")
    _loading.visible = true
    await get_tree().process_frame
    await get_tree().process_frame
    get_tree().change_scene_to_file(GAME_SCENE)

# ---------- modal oynalar ----------
func _open_modal(title_key: String, width: float) -> VBoxContainer:
    _close_modal()
    var layer := Control.new()
    add_child(layer)
    layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    move_child(_fade, get_child_count() - 1)
    var dim := ColorRect.new()
    dim.color = Color(0, 0, 0, 0.74)
    layer.add_child(dim)
    dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    var center := CenterContainer.new()
    layer.add_child(center)
    center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    var panel := PanelContainer.new()
    var sb := UIKit.box(Color(0.06, 0.06, 0.07, 0.97), YELLOW, 3, 28)
    sb.content_margin_left = 40
    sb.content_margin_right = 40
    sb.content_margin_top = 18
    sb.content_margin_bottom = 22
    panel.add_theme_stylebox_override("panel", sb)
    panel.custom_minimum_size = Vector2(minf(width, _vp().x - 60.0), 0)
    center.add_child(panel)
    var content := VBoxContainer.new()
    content.add_theme_constant_override("separation", 10)
    panel.add_child(content)
    var title := UIKit.make_label("", 44, YELLOW)
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    content.add_child(title)
    _reg(title, func(): return Settings.t(title_key))
    title.text = Settings.t(title_key)
    panel.resized.connect(func(): panel.pivot_offset = panel.size * 0.5)
    layer.modulate.a = 0.0
    panel.scale = Vector2(0.92, 0.92)
    var tw := create_tween().set_parallel(true)
    tw.tween_property(layer, "modulate:a", 1.0, 0.18)
    tw.tween_property(panel, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
    _modal = layer
    return content

func _close_modal() -> void:
    if _modal and is_instance_valid(_modal):
        _modal.queue_free()
    _modal = null
    _lang_buttons.clear()

# ---------- til tanlash ----------
func _open_language(first: bool) -> void:
    var content := _open_modal("choose_lang", 640.0)
    for code in Settings.LANGS:
        var b := UIKit.make_button(Settings.LANG_NATIVE[code], code == Settings.language and Settings.language_chosen, 46, 100)
        content.add_child(b)
        _lang_buttons[code] = b
        b.pressed.connect(func(): _pick_language(code, first))
    if not first:
        var back := UIKit.make_button("", false, 34, 74)
        content.add_child(back)
        _reg(back, func(): return Settings.t("back"))
        back.text = Settings.t("back")
        back.pressed.connect(_close_modal)

func _pick_language(code: String, first: bool) -> void:
    Settings.set_language(code)
    _refresh_texts()
    for c in _lang_buttons:
        UIKit.style_button(_lang_buttons[c], c == code)
    if first:
        var m := _modal
        await get_tree().create_timer(0.28).timeout
        if _modal == m:
            _close_modal()

# ---------- sozlamalar ----------
func _row_label(row: HBoxContainer, key: String) -> void:
    var lab := UIKit.make_label(Settings.t(key), 28, Color(1, 1, 1), false)
    lab.custom_minimum_size.x = 330
    lab.size_flags_vertical = Control.SIZE_SHRINK_CENTER
    row.add_child(lab)
    _reg(lab, func(): return Settings.t(key))

func _row_slider(parent: Control, key: String, minv: float, maxv: float, val: float, on_change: Callable, fmt: Callable) -> void:
    var row := HBoxContainer.new()
    row.add_theme_constant_override("separation", 20)
    parent.add_child(row)
    _row_label(row, key)
    var sl := UIKit.make_slider(minv, maxv, val)
    sl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    sl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
    row.add_child(sl)
    var vl := UIKit.make_label(fmt.call(val), 28, YELLOW)
    vl.custom_minimum_size.x = 96
    vl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
    vl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
    row.add_child(vl)
    sl.value_changed.connect(func(v: float):
        on_change.call(v)
        vl.text = fmt.call(v))

func _row_segments(parent: Control, key: String, keys: Array, current: int, on_pick: Callable) -> void:
    var row := HBoxContainer.new()
    row.add_theme_constant_override("separation", 20)
    parent.add_child(row)
    _row_label(row, key)
    var seg := HBoxContainer.new()
    seg.add_theme_constant_override("separation", 10)
    seg.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    row.add_child(seg)
    var btns: Array = []
    for i in keys.size():
        var b := UIKit.make_button(Settings.t(keys[i]), i == current, 26, 56)
        b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        seg.add_child(b)
        btns.append(b)
        _reg(b, func(): return Settings.t(keys[i]))
        b.pressed.connect(func():
            for j in btns.size():
                UIKit.style_button(btns[j], j == i)
            on_pick.call(i))

func _section(parent: Control, key: String) -> void:
    var l := UIKit.make_label(Settings.t(key), 26, Color(1, 1, 1, 0.55))
    parent.add_child(l)
    _reg(l, func(): return Settings.t(key))

func _open_settings() -> void:
    var content := _open_modal("settings", 900.0)
    var pct := func(v: float) -> String: return "%d%%" % int(round(v * 100.0))
    _row_slider(content, "music", 0.0, 1.0, Settings.music_vol, func(v): Settings.music_vol = v; Settings.apply_audio(), pct)
    _row_slider(content, "sfx", 0.0, 1.0, Settings.sfx_vol, func(v): Settings.sfx_vol = v; Settings.apply_audio(), pct)
    _row_segments(content, "graphics", ["q_low", "q_mid", "q_high"], Settings.quality, func(i): Settings.quality = i)
    var scales := [0.8, 1.0, 1.25]
    var cur := 1
    var best := 99.0
    for i in scales.size():
        if absf(scales[i] - Settings.button_scale) < best:
            best = absf(scales[i] - Settings.button_scale)
            cur = i
    _row_segments(content, "btn_size", ["s_small", "s_mid", "s_large"], cur, func(i): Settings.button_scale = scales[i])
    _row_slider(content, "btn_opacity", 0.3, 1.0, Settings.button_opacity, func(v): Settings.button_opacity = v, pct)
    _row_slider(content, "steer", 0.6, 1.5, Settings.steer_sens, func(v): Settings.steer_sens = v, func(v: float) -> String: return "x%.1f" % v)
    var btn_row := HBoxContainer.new()
    btn_row.add_theme_constant_override("separation", 20)
    content.add_child(btn_row)
    var save := UIKit.make_button("", true, 34, 72)
    save.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    btn_row.add_child(save)
    _reg(save, func(): return Settings.t("save"))
    save.text = Settings.t("save")
    save.pressed.connect(func():
        Settings.save()
        save.text = Settings.t("saved")
        var tw := save.create_tween()
        tw.tween_interval(1.1)
        tw.tween_callback(func(): save.text = Settings.t("save")))
    var back := UIKit.make_button("", false, 34, 72)
    back.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    btn_row.add_child(back)
    _reg(back, func(): return Settings.t("back"))
    back.text = Settings.t("back")
    back.pressed.connect(func():
        Settings.save()
        _close_modal())

# ---------- Android "orqaga" tugmasi ----------
func _notification(what: int) -> void:
    if what == NOTIFICATION_WM_GO_BACK_REQUEST:
        if _modal and is_instance_valid(_modal) and Settings.language_chosen:
            Settings.save()
            _close_modal()
        else:
            get_tree().quit()
