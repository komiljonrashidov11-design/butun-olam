extends Camera3D
## Silliq kuzatuvchi kamera. Mashinaning bolasi (child) bo'lib, lekin top_level —
## ya'ni mashinaning transformini qattiq meros qilmaydi, o'zi yumshoq ergashadi.

@export var distance := 7.0          ## mashina orqasidagi masofa
@export var height := 3.2            ## mashina ustidagi balandlik
@export var look_height := 1.2       ## qaysi balandlikka qarash
@export var position_smoothing := 8.0
@export var rotation_smoothing := 4.0
@export var base_fov := 70.0
@export var speed_fov_boost := 10.0  ## tezlikda FOV kengayishi
@export var max_speed := 17.0

var _target: Node3D
var _yaw := 0.0

func _ready() -> void:
    top_level = true
    _target = get_parent() as Node3D
    _yaw = _target.global_rotation.y
    global_position = _desired_position()
    _look()

func _process(delta: float) -> void:
    if _target == null:
        return
    _yaw = lerp_angle(_yaw, _target.global_rotation.y, 1.0 - exp(-rotation_smoothing * delta))
    global_position = global_position.lerp(_desired_position(), 1.0 - exp(-position_smoothing * delta))
    _look()
    var speed := 0.0
    if "current_speed" in _target:
        speed = absf(_target.current_speed)
    fov = lerpf(fov, base_fov + speed_fov_boost * clampf(speed / max_speed, 0.0, 1.0), 1.0 - exp(-3.0 * delta))

func _desired_position() -> Vector3:
    var behind := Vector3(sin(_yaw), 0.0, cos(_yaw))
    return _target.global_position + behind * distance + Vector3.UP * height

func _look() -> void:
    look_at(_target.global_position + Vector3.UP * look_height, Vector3.UP)
