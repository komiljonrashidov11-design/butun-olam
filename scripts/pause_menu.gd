extends CanvasLayer
## O'yin ichidagi pauza tugmasi va menyusi (davom etish / bosh menyuga qaytish).

const UIKit := preload("res://scripts/ui_kit.gd")
const YELLOW := Color(1.0, 0.82, 0.0)
var pause_btn: Button
var overlay: Control = null

func _ready() -> void:
    layer = 20
    process_mode = Node.PROCESS_MODE_ALWAYS
    pause_btn = UIKit.make_button("II", false, 38, 84)
    pause_btn.anchor_left = 1.0
    pause_btn.anchor_right = 1.0
    pause_btn.offset_left = -108.0
    pause_btn.offset_right = -24.0
    pause_btn.offset_top = 84.0
    pause_btn.offset_bottom = 168.0
    pause_btn.pressed.connect(toggle)
    add_child(pause_btn)
    var fade := ColorRect.new()
    fade.color = Color(0, 0, 0, 1)
    fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
    add_child(fade)
    fade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    var tw := fade.create_tween()
    tw.tween_property(fade, "modulate:a", 0.0, 0.7)
    tw.tween_callback(fade.queue_free)

func toggle() -> void:
    if overlay and is_instance_valid(overlay):
        _resume()
    else:
        _open()

func _open() -> void:
    get_tree().paused = true
    overlay = Control.new()
    add_child(overlay)
    overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    var dim := ColorRect.new()
    dim.color = Color(0, 0, 0, 0.72)
    overlay.add_child(dim)
    dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    var center := CenterContainer.new()
    overlay.add_child(center)
    center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    var panel := PanelContainer.new()
    var sb := UIKit.box(Color(0.06, 0.06, 0.07, 0.97), YELLOW, 3, 28)
    sb.content_margin_left = 40
    sb.content_margin_right = 40
    sb.content_margin_top = 28
    sb.content_margin_bottom = 30
    panel.add_theme_stylebox_override("panel", sb)
    panel.custom_minimum_size = Vector2(560, 0)
    center.add_child(panel)
    var box := VBoxContainer.new()
    box.add_theme_constant_override("separation", 18)
    panel.add_child(box)
    var title := UIKit.make_label(Settings.t("paused"), 56, YELLOW)
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    box.add_child(title)
    var resume := UIKit.make_button(Settings.t("resume"), true, 42, 100)
    resume.pressed.connect(_resume)
    box.add_child(resume)
    var menu := UIKit.make_button(Settings.t("to_menu"), false, 36, 84)
    menu.pressed.connect(_to_menu)
    box.add_child(menu)

func _resume() -> void:
    get_tree().paused = false
    if overlay and is_instance_valid(overlay):
        overlay.queue_free()
    overlay = null

func _to_menu() -> void:
    Settings.save()
    get_tree().paused = false
    get_tree().change_scene_to_file("res://scenes/menu.tscn")

func _notification(what: int) -> void:
    if what == NOTIFICATION_WM_GO_BACK_REQUEST:
        toggle()
