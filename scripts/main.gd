extends Node3D

func _ready() -> void:
    _setup_input()
    Settings.apply_graphics(self)

func _setup_input() -> void:
    _add_key_action("accelerate", [KEY_W, KEY_UP])
    _add_key_action("brake", [KEY_S, KEY_DOWN])
    _add_key_action("steer_left", [KEY_A, KEY_LEFT])
    _add_key_action("steer_right", [KEY_D, KEY_RIGHT])
    _add_key_action("handbrake", [KEY_SPACE])

func _add_key_action(action_name: String, keys: Array) -> void:
    if not InputMap.has_action(action_name):
        InputMap.add_action(action_name)
    for keycode in keys:
        var event := InputEventKey.new()
        event.physical_keycode = keycode
        InputMap.action_add_event(action_name, event)
