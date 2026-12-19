extends Node
## G'ildiraklar aylanadi, old g'ildiraklar buriladi, kuzov tezlanish/burilishda egiladi.

const WHEEL_R := 0.39
var car: CharacterBody3D
var spins: Array[Node3D] = []
var steers: Array[Node3D] = []
var body_pivot: Node3D
var _prev_speed := 0.0
var _pitch := 0.0
var _roll := 0.0
var ready_ok := false

func _ready() -> void:
    car = get_parent() as CharacterBody3D
    call_deferred("_setup")

func _setup() -> void:
    var model := car.get_node_or_null("DamasModel") as Node3D
    if model == null or model.get_child_count() == 0:
        return
    var world := model.get_child(0) as Node3D
    # kuzov egilishi uchun burilish markazi
    body_pivot = Node3D.new()
    body_pivot.name = "BodyPivot"
    car.add_child(body_pivot)
    model.reparent(body_pivot, true)
    # g'ildirak qismlarini guruhlaymiz
    var re := RegEx.new()
    re.compile("^(tire|rim|hub_center|lug)_(-?1)_(-?1)_22")
    var groups := {}
    for c in world.get_children():
        var m := re.search(String(c.name))
        if m:
            var key := m.get_string(2) + "_" + m.get_string(3)
            if not groups.has(key):
                groups[key] = []
            groups[key].append(c)
    for key in groups:
        var toks := String(key).split("_")
        var sx := int(toks[0])
        var ay := int(toks[1])
        var steer := Node3D.new()
        steer.position = Vector3(sx * 0.91, ay * 1.22, 0.48)
        world.add_child(steer)
        var spin := Node3D.new()
        steer.add_child(spin)
        for part in groups[key]:
            (part as Node3D).reparent(spin, true)
        spins.append(spin)
        if ay > 0:
            steers.append(steer)
    ready_ok = true

func _physics_process(delta: float) -> void:
    if not ready_ok:
        return
    var speed: float = car.current_speed
    for sp in spins:
        sp.rotation.x -= speed * delta / WHEEL_R
    var st: float = car._steer_smooth
    for s in steers:
        s.rotation.z = st * 0.45
    var accel := (speed - _prev_speed) / maxf(delta, 0.0001)
    _prev_speed = speed
    var k := 1.0 - exp(-6.0 * delta)
    _pitch = lerpf(_pitch, clampf(accel * 0.003, -0.05, 0.05), k)
    _roll = lerpf(_roll, -st * clampf(absf(speed) / 17.0, 0.0, 1.0) * 0.06, k)
    body_pivot.rotation = Vector3(_pitch, 0.0, _roll)
