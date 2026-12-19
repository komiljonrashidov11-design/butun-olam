extends Node3D
## Kichik shaharni kod orqali quradi: ko'chalar, binolar, daraxtlar, ko'rinmas devorlar.
## Bu PITNAK'ning haqiqiy xaritasi EMAS — o'ynash uchun sinov shahri.

var STREETS := PackedFloat32Array([-120.0, -60.0, 0.0, 60.0, 120.0])
const ROAD_HALF := 6.0
const ROAD_TOP := 0.05
const EXTENT := 150.0

var rng := RandomNumberGenerator.new()

func _ready() -> void:
    rng.seed = 20261219   # har safar bir xil shahar
    _setup_sky()
    _build_roads()
    _build_buildings()
    _build_trees()
    _build_walls()

func _setup_sky() -> void:
    var we := get_node_or_null("../WorldEnvironment") as WorldEnvironment
    if we == null:
        return
    var mat := ProceduralSkyMaterial.new()
    mat.sky_top_color = Color(0.25, 0.5, 0.85)
    mat.sky_horizon_color = Color(0.75, 0.85, 0.95)
    mat.ground_horizon_color = Color(0.75, 0.85, 0.95)
    mat.ground_bottom_color = Color(0.6, 0.6, 0.55)
    var sky := Sky.new()
    sky.sky_material = mat
    var env := Environment.new()
    env.background_mode = Environment.BG_SKY
    env.sky = sky
    env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    env.ambient_light_color = Color(0.75, 0.78, 0.82)
    env.ambient_light_energy = 0.8
    we.environment = env

func _box(parent: Node, size: Vector3, pos: Vector3, mat: Material) -> MeshInstance3D:
    var mi := MeshInstance3D.new()
    var bm := BoxMesh.new()
    bm.size = size
    mi.mesh = bm
    mi.material_override = mat
    mi.position = pos
    parent.add_child(mi)
    return mi

func _flat_mat(c: Color) -> StandardMaterial3D:
    var m := StandardMaterial3D.new()
    m.albedo_color = c
    m.roughness = 1.0
    return m

func _near_street(t: float, margin: float) -> bool:
    for sj in STREETS:
        if absf(t - sj) < margin:
            return true
    return false

func _build_roads() -> void:
    var roads := Node3D.new()
    roads.name = "Roads"
    add_child(roads)
    var asphalt := _flat_mat(Color(0.2, 0.2, 0.22))
    var white := _flat_mat(Color(0.95, 0.95, 0.9))
    var cy := ROAD_TOP - 0.05
    var w := ROAD_HALF * 2.0
    # X o'qi bo'ylab ko'chalar (to'liq uzunlik)
    for s in STREETS:
        _box(roads, Vector3(EXTENT * 2.0, 0.1, w), Vector3(0, cy, s), asphalt)
    # Z o'qi bo'ylab ko'chalar — chorrahalarda ustma-ust tushmasligi uchun bo'laklarga
    var segs: Array = []
    segs.append([-EXTENT, STREETS[0] - ROAD_HALF])
    for i in range(STREETS.size() - 1):
        segs.append([STREETS[i] + ROAD_HALF, STREETS[i + 1] - ROAD_HALF])
    segs.append([STREETS[STREETS.size() - 1] + ROAD_HALF, EXTENT])
    for sx in STREETS:
        for sg in segs:
            var z0: float = sg[0]
            var z1: float = sg[1]
            _box(roads, Vector3(w, 0.1, z1 - z0), Vector3(sx, cy, (z0 + z1) * 0.5), asphalt)
    # o'rta chiziq (uzun-uzun)
    var t := -EXTENT + 6.0
    while t < EXTENT - 6.0:
        if not _near_street(t, 9.0):
            for s in STREETS:
                _box(roads, Vector3(3.0, 0.06, 0.25), Vector3(t, ROAD_TOP + 0.03, s), white)
                _box(roads, Vector3(0.25, 0.06, 3.0), Vector3(s, ROAD_TOP + 0.03, t), white)
        t += 8.0

func _make_wall_texture() -> ImageTexture:
    var n := 32
    var img := Image.create(n, n, false, Image.FORMAT_RGBA8)
    img.fill(Color(1, 1, 1, 1))
    for y in range(7, 19):
        for x in range(9, 23):
            img.set_pixel(x, y, Color(0.32, 0.45, 0.6, 1))
    img.generate_mipmaps()
    return ImageTexture.create_from_image(img)

func _build_buildings() -> void:
    var bld := Node3D.new()
    bld.name = "Buildings"
    add_child(bld)
    var tex := _make_wall_texture()
    var palette := [
        Color(0.93, 0.87, 0.72), Color(0.85, 0.75, 0.6), Color(0.92, 0.92, 0.9),
        Color(0.7, 0.8, 0.85), Color(0.88, 0.7, 0.55), Color(0.75, 0.85, 0.7),
    ]
    for i in range(STREETS.size() - 1):
        var cx := (STREETS[i] + STREETS[i + 1]) * 0.5
        for j in range(STREETS.size() - 1):
            var cz := (STREETS[j] + STREETS[j + 1]) * 0.5
            for ox in [-11.0, 11.0]:
                for oz in [-11.0, 11.0]:
                    if rng.randf() < 0.12:
                        continue    # bo'sh maydon
                    var w := rng.randf_range(12.0, 19.0)
                    var d := rng.randf_range(12.0, 19.0)
                    var h := rng.randf_range(7.0, 14.0) if rng.randf() < 0.7 else rng.randf_range(16.0, 28.0)
                    var pos := Vector3(cx + ox, h * 0.5, cz + oz)
                    var body := StaticBody3D.new()
                    body.position = pos
                    bld.add_child(body)
                    var cs := CollisionShape3D.new()
                    var bs := BoxShape3D.new()
                    bs.size = Vector3(w, h, d)
                    cs.shape = bs
                    body.add_child(cs)
                    var mat := StandardMaterial3D.new()
                    mat.albedo_texture = tex
                    mat.albedo_color = palette[rng.randi() % palette.size()]
                    mat.uv1_scale = Vector3((w + d) * 0.5 / 4.0, h / 3.5, 1.0)
                    mat.roughness = 1.0
                    _box(body, Vector3(w, h, d), Vector3.ZERO, mat)

func _build_trees() -> void:
    var xf: Array[Transform3D] = []
    var cf: Array[Transform3D] = []
    for s in STREETS:
        for side in [-7.5, 7.5]:
            var t := -EXTENT + 6.0
            while t < EXTENT - 6.0:
                if not _near_street(t, 10.0):
                    for axis in 2:
                        var sc := rng.randf_range(0.8, 1.3)
                        var j := rng.randf_range(-0.6, 0.6)
                        var p := Vector3(t + j, 0, s + side) if axis == 0 else Vector3(s + side, 0, t + j)
                        var b := Basis.from_scale(Vector3.ONE * sc)
                        xf.append(Transform3D(b, p + Vector3(0, 1.0 * sc, 0)))
                        cf.append(Transform3D(b, p + Vector3(0, 3.2 * sc, 0)))
                t += 14.0
    var trunk := CylinderMesh.new()
    trunk.top_radius = 0.2
    trunk.bottom_radius = 0.28
    trunk.height = 2.0
    trunk.material = _flat_mat(Color(0.4, 0.28, 0.16))
    var crown := SphereMesh.new()
    crown.radius = 1.7
    crown.height = 3.4
    crown.radial_segments = 8
    crown.rings = 4
    crown.material = _flat_mat(Color(0.2, 0.5, 0.2))
    _multimesh("TreeTrunks", trunk, xf)
    _multimesh("TreeCrowns", crown, cf)

func _multimesh(node_name: String, mesh: Mesh, xforms: Array[Transform3D]) -> void:
    var mm := MultiMesh.new()
    mm.transform_format = MultiMesh.TRANSFORM_3D
    mm.mesh = mesh
    mm.instance_count = xforms.size()
    for i in xforms.size():
        mm.set_instance_transform(i, xforms[i])
    var mmi := MultiMeshInstance3D.new()
    mmi.name = node_name
    mmi.multimesh = mm
    add_child(mmi)

func _build_walls() -> void:
    var body := StaticBody3D.new()
    body.name = "BoundaryWalls"
    add_child(body)
    var e := EXTENT + 20.0
    for spec in [[Vector3(e * 2.0, 10, 2), Vector3(0, 5, e)], [Vector3(e * 2.0, 10, 2), Vector3(0, 5, -e)],
            [Vector3(2, 10, e * 2.0), Vector3(e, 5, 0)], [Vector3(2, 10, e * 2.0), Vector3(-e, 5, 0)]]:
        var cs := CollisionShape3D.new()
        var bs := BoxShape3D.new()
        bs.size = spec[0]
        cs.shape = bs
        cs.position = spec[1]
        body.add_child(cs)
