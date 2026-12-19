extends Node
## Taksi vazifasi: yo'lovchini oling -> manzilga olib boring -> pul ishlang.

var STREETS := PackedFloat32Array([-120.0, -60.0, 0.0, 60.0, 120.0])
const FARE_PER_METER := 120      # so'm
const ARRIVE_RADIUS := 6.0

var car: Node3D
var hud: Node
var picking_up := true
var target := Vector3.ZERO
var pickup_pos := Vector3.ZERO
var money := 0
var marker: Node3D
var disc_mat: StandardMaterial3D
var beam_mat: StandardMaterial3D
var rng := RandomNumberGenerator.new()

func _ready() -> void:
    rng.randomize()
    car = get_node("../Car") as Node3D
    hud = get_node("../HUD")
    _make_marker()
    _next_pickup()

func _flat_dist(a: Vector3, b: Vector3) -> float:
    return Vector2(a.x - b.x, a.z - b.z).length()

func _make_marker() -> void:
    marker = Node3D.new()
    add_child(marker)
    disc_mat = _glow_mat()
    beam_mat = _glow_mat()
    var disc := MeshInstance3D.new()
    var dm := CylinderMesh.new()
    dm.top_radius = 4.0
    dm.bottom_radius = 4.0
    dm.height = 0.2
    disc.mesh = dm
    disc.material_override = disc_mat
    disc.position = Vector3(0, 0.2, 0)
    marker.add_child(disc)
    var beam := MeshInstance3D.new()
    var bm := CylinderMesh.new()
    bm.top_radius = 0.6
    bm.bottom_radius = 0.6
    bm.height = 30.0
    beam.mesh = bm
    beam.material_override = beam_mat
    beam.position = Vector3(0, 15.0, 0)
    marker.add_child(beam)

func _glow_mat() -> StandardMaterial3D:
    var m := StandardMaterial3D.new()
    m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    return m

func _set_marker(pos: Vector3, col: Color) -> void:
    marker.global_position = pos
    disc_mat.albedo_color = Color(col.r, col.g, col.b, 0.6)
    beam_mat.albedo_color = Color(col.r, col.g, col.b, 0.3)

func _random_spot(from: Vector3, min_d: float, max_d: float) -> Vector3:
    for i in 300:
        var s := STREETS[rng.randi() % STREETS.size()]
        var t := snappedf(rng.randf_range(-110.0, 110.0), 1.0)
        var near := false
        for sj in STREETS:
            if absf(t - sj) < 12.0:
                near = true
        if near:
            continue
        var lane := 3.0 if rng.randf() < 0.5 else -3.0
        var p := Vector3(s + lane, 0.0, t) if rng.randf() < 0.5 else Vector3(t, 0.0, s + lane)
        var d := _flat_dist(from, p)
        if d >= min_d and d <= max_d:
            return p
    return Vector3(0, 0, -60)

func _next_pickup() -> void:
    picking_up = true
    target = _random_spot(car.global_position, 60.0, 200.0)
    _set_marker(target, Color(1.0, 0.85, 0.1))
    hud.flash(Settings.t("m_new"))

func _physics_process(_delta: float) -> void:
    var d := _flat_dist(car.global_position, target)
    if d < ARRIVE_RADIUS:
        if picking_up:
            picking_up = false
            pickup_pos = target
            target = _random_spot(pickup_pos, 100.0, 260.0)
            _set_marker(target, Color(0.2, 0.9, 0.3))
            hud.flash(Settings.t("m_in"))
        else:
            var fare := int(_flat_dist(pickup_pos, target) * FARE_PER_METER / 500.0) * 500
            money += fare
            hud.set_money(money)
            hud.flash("+%d %s" % [fare, Settings.t("som")])
            _next_pickup()
        d = _flat_dist(car.global_position, target)
    var to_t := Vector3(target.x - car.global_position.x, 0.0, target.z - car.global_position.z)
    var fwd := -car.global_transform.basis.z
    fwd.y = 0.0
    var ang := fwd.signed_angle_to(to_t, Vector3.UP)
    hud.set_mission(Settings.t("m_pickup") if picking_up else Settings.t("m_drop"), d, -ang)
    hud.set_speed(absf(car.current_speed) * 3.6)
