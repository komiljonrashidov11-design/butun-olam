extends Node
## Shahar bo'ylab yuradigan mashinalar (o'ng tomonlama harakat).

const COUNT := 10
var STREETS := PackedFloat32Array([-120.0, -60.0, 0.0, 60.0, 120.0])
var rng := RandomNumberGenerator.new()
var lanes := []

func _ready() -> void:
    rng.seed = 7
    var colors := [Color(0.95, 0.95, 0.95), Color(0.7, 0.72, 0.75), Color(0.12, 0.12, 0.14),
        Color(0.6, 0.12, 0.12), Color(0.15, 0.3, 0.6), Color(0.95, 0.78, 0.1), Color(0.45, 0.45, 0.48)]
    var made := 0
    var tries := 0
    while made < COUNT and tries < 200:
        tries += 1
        var s := STREETS[rng.randi() % STREETS.size()]
        var axis := rng.randi() % 2
        var dsg := 1.0 if rng.randf() < 0.5 else -1.0
        var t := rng.randf_range(-130.0, 130.0)
        var near := false
        for sj in STREETS:
            if absf(t - sj) < 16.0:
                near = true
        if near:
            continue
        var d := Vector3.ZERO
        var pos := Vector3.ZERO
        if axis == 0:   # X o'qi bo'ylab
            d = Vector3(dsg, 0, 0)
            pos = Vector3(t, 0.05, s + 3.0 * dsg)
        else:
            d = Vector3(0, 0, dsg)
            pos = Vector3(s - 3.0 * dsg, 0.05, t)
        # o'yinchi boshlanadigan joy va boshqa mashinalardan uzoqroq
        if Vector2(pos.x, pos.z).distance_to(Vector2(0, 30)) < 30.0:
            continue
        var clash := false
        for o in lanes:
            if Vector2(o.x, o.z).distance_to(Vector2(pos.x, pos.z)) < 25.0:
                clash = true
        if clash:
            continue
        lanes.append(pos)
        _spawn(pos, d, colors[rng.randi() % colors.size()])
        made += 1

func _mat(c: Color) -> StandardMaterial3D:
    var m := StandardMaterial3D.new()
    m.albedo_color = c
    m.roughness = 0.6
    return m

func _mesh(parent: Node3D, mesh: Mesh, pos: Vector3, mat: Material) -> MeshInstance3D:
    var mi := MeshInstance3D.new()
    mi.mesh = mesh
    mi.material_override = mat
    mi.position = pos
    parent.add_child(mi)
    return mi

func _spawn(pos: Vector3, d: Vector3, color: Color) -> void:
    var car := AnimatableBody3D.new()
    car.set_script(load("res://scripts/traffic_car.gd"))
    car.set("dir", d)
    car.set("cruise", rng.randf_range(8.0, 13.0))
    car.position = pos
    car.rotation.y = atan2(-d.x, -d.z)
    var cs := CollisionShape3D.new()
    var bs := BoxShape3D.new()
    bs.size = Vector3(1.9, 1.4, 4.0)
    cs.shape = bs
    cs.position = Vector3(0, 0.75, 0)
    car.add_child(cs)
    var body := BoxMesh.new()
    body.size = Vector3(1.8, 0.75, 4.0)
    _mesh(car, body, Vector3(0, 0.65, 0), _mat(color))
    var cab := BoxMesh.new()
    cab.size = Vector3(1.6, 0.6, 2.1)
    _mesh(car, cab, Vector3(0, 1.3, 0.2), _mat(Color(0.14, 0.2, 0.28)))
    var wm := CylinderMesh.new()
    wm.top_radius = 0.34
    wm.bottom_radius = 0.34
    wm.height = 0.25
    wm.radial_segments = 10
    var wmat := _mat(Color(0.06, 0.06, 0.06))
    for sx in [-0.9, 0.9]:
        for sz in [-1.25, 1.25]:
            var w := _mesh(car, wm, Vector3(sx, 0.36, sz), wmat)
            w.rotation.z = PI * 0.5
    add_child(car)
