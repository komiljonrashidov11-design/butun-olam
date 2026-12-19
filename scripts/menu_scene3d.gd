extends Node3D
## Menyu foni: aylanib turadigan taksi krossover (kompakt SUV), qora studiya, sariq yorug'lik.
## Bu Chevrolet'ning rasmiy modeli emas — kodda yasalgan umumiy krossover.

var car: Node3D
var cam: Camera3D
var _t := 0.0
const CAR_X := 2.6

func _ready() -> void:
    var env := Environment.new()
    env.background_mode = Environment.BG_COLOR
    env.background_color = Color(0.025, 0.025, 0.03)
    env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    env.ambient_light_color = Color(0.4, 0.4, 0.46)
    env.ambient_light_energy = 0.9
    env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
    var we := WorldEnvironment.new()
    we.environment = env
    add_child(we)

    var key := DirectionalLight3D.new()
    key.rotation_degrees = Vector3(-35.0, -40.0, 0.0)
    key.light_energy = 1.7
    key.light_color = Color(1.0, 0.96, 0.9)
    add_child(key)
    var rim := OmniLight3D.new()
    rim.position = Vector3(CAR_X - 4.0, 2.5, -4.0)
    rim.light_color = Color(1.0, 0.8, 0.1)
    rim.light_energy = 3.0
    rim.omni_range = 14.0
    add_child(rim)
    var fill := OmniLight3D.new()
    fill.position = Vector3(CAR_X + 4.0, 2.0, 4.0)
    fill.light_color = Color(0.8, 0.85, 1.0)
    fill.light_energy = 2.2
    fill.omni_range = 14.0
    add_child(fill)

    _build_floor()
    car = _build_car()
    car.position = Vector3(CAR_X, 0.0, 0.0)
    add_child(car)

    cam = Camera3D.new()
    cam.fov = 32.0
    cam.position = Vector3(0.2, 1.7, 11.0)
    add_child(cam)
    cam.look_at(Vector3(2.0, 0.75, 0.0), Vector3.UP)

func _process(delta: float) -> void:
    _t += delta
    car.rotation.y = -0.65 + _t * 0.28
    cam.position.y = 1.7 + sin(_t * 0.45) * 0.06

func _mat(c: Color, metallic: float = 0.0, rough: float = 0.6) -> StandardMaterial3D:
    var m := StandardMaterial3D.new()
    m.albedo_color = c
    m.metallic = metallic
    m.roughness = rough
    return m

func _glow(c: Color, energy: float = 2.0) -> StandardMaterial3D:
    var m := StandardMaterial3D.new()
    m.albedo_color = c
    m.emission_enabled = true
    m.emission = c
    m.emission_energy_multiplier = energy
    return m

func _unshaded(c: Color) -> StandardMaterial3D:
    var m := StandardMaterial3D.new()
    m.albedo_color = c
    m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    return m

func _build_floor() -> void:
    var disc := MeshInstance3D.new()
    var cm := CylinderMesh.new()
    cm.top_radius = 6.5
    cm.bottom_radius = 6.5
    cm.height = 0.1
    cm.radial_segments = 48
    disc.mesh = cm
    disc.material_override = _mat(Color(0.06, 0.06, 0.07), 0.3, 0.35)
    disc.position = Vector3(CAR_X, -0.05, 0.0)
    add_child(disc)
    for spec in [[3.6, 0.05, Color(1.0, 0.82, 0.0)], [4.3, 0.025, Color(0.5, 0.42, 0.0)]]:
        var ring := MeshInstance3D.new()
        var tm := TorusMesh.new()
        tm.inner_radius = float(spec[0])
        tm.outer_radius = float(spec[0]) + float(spec[1])
        tm.rings = 64
        tm.ring_segments = 4
        ring.mesh = tm
        ring.material_override = _unshaded(spec[2])
        ring.position = Vector3(CAR_X, 0.01, 0.0)
        ring.scale = Vector3(1, 0.2, 1)
        add_child(ring)

func _box(parent: Node3D, size: Vector3, pos: Vector3, mat: Material) -> MeshInstance3D:
    var mi := MeshInstance3D.new()
    var bm := BoxMesh.new()
    bm.size = size
    mi.mesh = bm
    mi.material_override = mat
    mi.position = pos
    parent.add_child(mi)
    return mi

func _extrude(parent: Node3D, pts: Array, width: float, mat: Material) -> void:
    # yon profil (x = uzunlik/Z, y = balandlik) ni kenglik bo'ylab cho'zadi
    var st := SurfaceTool.new()
    st.begin(Mesh.PRIMITIVE_TRIANGLES)
    st.set_smooth_group(-1)
    var hw := width * 0.5
    var n := pts.size()
    for side in [-1.0, 1.0]:
        for i in range(1, n - 1):
            for k in [0, i, i + 1]:
                var p: Vector2 = pts[k]
                st.add_vertex(Vector3(side * hw, p.y, p.x))
    for i in n:
        var a: Vector2 = pts[i]
        var b: Vector2 = pts[(i + 1) % n]
        var va := Vector3(-hw, a.y, a.x)
        var vb := Vector3(-hw, b.y, b.x)
        var vc := Vector3(hw, b.y, b.x)
        var vd := Vector3(hw, a.y, a.x)
        for v in [va, vb, vc, va, vc, vd]:
            st.add_vertex(v)
    st.generate_normals()
    var mi := MeshInstance3D.new()
    mi.mesh = st.commit()
    mi.material_override = mat
    parent.add_child(mi)

func _build_car() -> Node3D:
    var c := Node3D.new()
    var paint := _mat(Color(0.96, 0.96, 0.95), 0.35, 0.3)
    var dark := _mat(Color(0.07, 0.07, 0.08), 0.1, 0.7)
    var glass := _mat(Color(0.07, 0.09, 0.13), 0.6, 0.08)
    glass.cull_mode = BaseMaterial3D.CULL_DISABLED
    var yellow := _mat(Color(1.0, 0.82, 0.0), 0.0, 0.5)
    # kuzov (pastki qism) — old tomoni +Z
    _box(c, Vector3(1.82, 0.66, 4.3), Vector3(0, 0.55, 0), paint)
    # kapot qiyaligi
    _extrude(c, [Vector2(2.15, 0.88), Vector2(1.0, 0.98), Vector2(1.0, 0.88)], 1.8, paint)
    # sariq taksi chizig'i
    _box(c, Vector3(1.835, 0.2, 3.7), Vector3(0, 0.5, -0.05), yellow)
    # oynalar (greenhouse) va tom
    _extrude(c, [Vector2(1.05, 0.88), Vector2(0.4, 1.55), Vector2(-1.45, 1.55), Vector2(-1.95, 0.88)], 1.62, glass)
    _box(c, Vector3(1.64, 0.06, 1.85), Vector3(0, 1.58, -0.52), paint)
    _box(c, Vector3(0.08, 0.05, 1.7), Vector3(-0.78, 1.64, -0.52), dark)    # tom relslari
    _box(c, Vector3(0.08, 0.05, 1.7), Vector3(0.78, 1.64, -0.52), dark)
    # bamperlar
    _box(c, Vector3(1.78, 0.3, 0.16), Vector3(0, 0.36, 2.16), dark)
    _box(c, Vector3(1.78, 0.3, 0.16), Vector3(0, 0.36, -2.16), dark)
    # chiroqlar
    _box(c, Vector3(0.5, 0.13, 0.06), Vector3(-0.58, 0.78, 2.17), _glow(Color(1, 0.97, 0.85), 2.5))
    _box(c, Vector3(0.5, 0.13, 0.06), Vector3(0.58, 0.78, 2.17), _glow(Color(1, 0.97, 0.85), 2.5))
    _box(c, Vector3(0.45, 0.13, 0.06), Vector3(-0.62, 0.8, -2.17), _glow(Color(1, 0.1, 0.05), 2.0))
    _box(c, Vector3(0.45, 0.13, 0.06), Vector3(0.62, 0.8, -2.17), _glow(Color(1, 0.1, 0.05), 2.0))
    # radiator panjarasi
    _box(c, Vector3(0.7, 0.14, 0.05), Vector3(0, 0.62, 2.17), dark)
    # taksi belgisi
    _box(c, Vector3(0.58, 0.17, 0.24), Vector3(0, 1.72, -0.35), _glow(Color(1.0, 0.82, 0.0), 1.6))
    # g'ildiraklar
    var tire := CylinderMesh.new()
    tire.top_radius = 0.37
    tire.bottom_radius = 0.37
    tire.height = 0.28
    tire.radial_segments = 20
    var rim := CylinderMesh.new()
    rim.top_radius = 0.22
    rim.bottom_radius = 0.22
    rim.height = 0.3
    rim.radial_segments = 12
    var tmat := _mat(Color(0.04, 0.04, 0.04), 0.0, 0.9)
    var rmat := _mat(Color(0.75, 0.75, 0.78), 0.8, 0.25)
    for sx in [-0.9, 0.9]:
        for sz in [-1.38, 1.38]:
            var w := MeshInstance3D.new()
            w.mesh = tire
            w.material_override = tmat
            w.position = Vector3(sx, 0.37, sz)
            w.rotation.z = PI * 0.5
            c.add_child(w)
            var r := MeshInstance3D.new()
            r.mesh = rim
            r.material_override = rmat
            r.position = Vector3(sx * 1.01, 0.37, sz)
            r.rotation.z = PI * 0.5
            c.add_child(r)
    # eshiklardagi yozuv
    for side in [-1.0, 1.0]:
        var lb := Label3D.new()
        lb.text = "PITNAK TAXI"
        lb.font_size = 64
        lb.pixel_size = 0.0052
        lb.modulate = Color(0.05, 0.05, 0.05)
        lb.outline_size = 0
        lb.position = Vector3(side * 0.925, 0.5, -0.05)
        lb.rotation_degrees = Vector3(0, 90.0 * side, 0)
        c.add_child(lb)
    return c
