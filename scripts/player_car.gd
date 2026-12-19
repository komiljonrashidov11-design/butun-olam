extends CharacterBody3D

@export var forward_speed := 17.0
@export var reverse_speed := 7.0
@export var acceleration := 11.0
@export var braking := 22.0
@export var steering_speed := 1.65
@export var steer_response := 7.0    ## burilish tugmasi bosilganda g'ildirak javob tezligi
@export var drag := 5.0

var current_speed := 0.0
var mobile_throttle := 0.0
var mobile_steer := 0.0              ## > 0 = chapga, < 0 = o'ngga
var _steer_smooth := 0.0
var throttle_amount := 0.0

func _ready() -> void:
    add_to_group("vehicles")

func _physics_process(delta: float) -> void:
    var throttle := Input.get_axis("brake", "accelerate")
    var steer := Input.get_axis("steer_right", "steer_left")   # chap = +1
    throttle = clamp(throttle + mobile_throttle, -1.0, 1.0)
    steer = clamp(steer + mobile_steer, -1.0, 1.0)
    throttle_amount = throttle
    _steer_smooth = move_toward(_steer_smooth, steer, steer_response * delta)

    if abs(throttle) > 0.01:
        var target := forward_speed if throttle > 0.0 else -reverse_speed
        current_speed = move_toward(current_speed, target * abs(throttle), acceleration * delta)
    else:
        current_speed = move_toward(current_speed, 0.0, drag * delta)

    if Input.is_action_pressed("handbrake"):
        current_speed = move_toward(current_speed, 0.0, braking * delta)

    if abs(current_speed) > 0.15:
        # Godot'da +rotate_y = chapga. Orqaga yurganda burilish teskari bo'ladi.
        rotate_y(_steer_smooth * steering_speed * Settings.steer_sens * delta * clamp(abs(current_speed) / 5.0, 0.25, 1.0) * signf(current_speed))

    var forward := -global_transform.basis.z
    velocity.x = forward.x * current_speed
    velocity.z = forward.z * current_speed
    if is_on_floor():
        velocity.y = 0.0
    else:
        velocity.y -= 20.0 * delta
    move_and_slide()
    if get_slide_collision_count() > 0:
        current_speed = velocity.dot(forward)   # devorga urilsa tezlik pasayadi

func set_mobile_throttle(value: float) -> void:
    mobile_throttle = clamp(value, -1.0, 1.0)

func set_mobile_steer(value: float) -> void:
    mobile_steer = clamp(value, -1.0, 1.0)
