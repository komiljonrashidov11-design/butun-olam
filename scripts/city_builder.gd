extends Node3D
## Shaharni kod orqali quradi: ko'chalar, yo'lakli kvartallar, binolar, daraxtlar,
## ko'cha chiroqlari, chorrahalar. Bu PITNAK'ning haqiqiy xaritasi EMAS.

var STREETS := PackedFloat32Array([-120.0, -60.0, 0.0, 60.0, 120.0])
const ROAD_HALF := 6.0
const ROAD_TOP := 0.05
const SIDEWALK_H := 0.2
const EXTENT := 150.0

var rng := RandomNumberGenerator.new()
var noise_tex: ImageTexture

func _ready() -> void:
    rng.seed = 20261219   # har safar bir xil shahar
    noise_tex = _make_noise_texture(0.18)
    _setup_light_and_sky()
    _setup_ground()
    _build_roads()
    _build_markings()
    _build_blocks()
    _build_trees_and_lights()
    _build_walls()

# ---------- yorug'lik, osmon ----------
func _setup_light_and_sky() -> void:
    var sun := get_node_or_null("../DirectionalLight3D") as DirectionalLight3D
    if sun:
        sun.rotation_degrees = Vector3(-38.0, -35.0, 0.0)
        sun.light_color = Color(1.0, 0.94, 0.84)
        sun.light_energy = 1.15
        sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
        sun.directional_shadow_max_distance = 90.0
    var we := get_node_or_null("../WorldEnvironment") as WorldEnvironment
    if we == null:
        return
    var mat := ProceduralSkyMaterial.new()
    mat.sky_top_color = Color(0.22, 0.47, 0.82)
    mat.sky_horizon_color = Color(0.78, 0.86, 0.94)
    mat.ground_horizon_color = Color(0.78, 0.86, 0.94)
    mat.ground_bottom_color = Color(0.6, 0.6, 0.55)
    var sky := Sky.new()
    sky.sky_material = mat
    var env := Environment.new()
    env.background_mode = Environment.BG_SKY
    env.sky = sky
    env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    env.ambient_light_color = Color(0.72, 0.76, 0.82)
    env.ambient_light_energy = 0.75
    env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
    env.fog_enabled = true
    env.fog_light_color = Color(0.78, 0.86, 0.94)
    env.fog_density = 0.0025
    we.environment = env

# ---------- materiallar ----------
func _make_noise_texture(amount: float) -> ImageTexture:
    var n := 64
    var img := Image.create(n, n, false, Image.FORMAT_RGBA8)
    for y in n:
        for x in n:
            var v := 1.0 - rng.randf() * amount
            img.set_pixel(x, y, Color(v, v, v, 1))
    img.generate_mipmaps()
    return ImageTexture.create_from_image(img)

func _flat_mat(c: Color) -> StandardMaterial3D:
    var m := StandardMaterial3D.new()
    m.albedo_color = c
    m.roughness = 1.0
    return m

func _world_mat(c: Color, tile: float) -> StandardMaterial3D:
    var m := _flat_mat(c)
    m.albedo_texture = noise_tex
    m.uv1_triplanar = true
    m.uv1_world_triplanar = true
    m.uv1_scale = Vector3(tile, tile, tile)
    return m

func _box(parent: Node, size: Vector3, pos: Vector3, mat: Material) -> MeshInstance3D:
    var mi := MeshInstance3D.new()
    var bm := BoxMesh.new()
    bm.size = size
    mi.mesh = bm
    mi.material_override = mat
    mi.position = pos
    parent.add_child(mi)
    return mi

func _near_street(t: float, margin: float) -> bool:
    for sj in STREETS:
        if absf(t - sj) < margin:
            return true
    return false

func _setup_ground() -> void:
    var gm := get_node_or_null("../Ground/Mesh") as MeshInstance3D
    if gm:
        gm.material_override = _world_mat(Color(0.6, 0.52, 0.36), 0.2)

# ---------- ko'chalar ----------
func _build_roads() -> void:
    var roads := Node3D.new()
    roads.name = "Roads"
    add_child(roads)
    var asphalt := _world_mat(Color(0.2, 0.2, 0.22), 0.25)
    var cy := ROAD_TOP - 0.05
    var w := ROAD_HALF * 2.0
    for s in STREETS:
        _box(roads, Vector3(EXTENT * 2.0, 0.1, w), Vector3(0, cy, s), asphalt)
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

func _build_markings() -> void:
    var xf: Array[Transform3D] = []
    var y := ROAD_TOP + 0.03
    # o'rta uzun-uzun chiziqlar
    var t := -EXTENT + 6.0
    while t < EXTENT - 6.0:
        if not _near_street(t, 12.0):
            for s in STREETS:
                xf.append(Transform3D(Basis.from_scale(Vector3(3.0, 0.06, 0.25)), Vector3(t, y, s)))
                xf.append(Transform3D(Basis.from_scale(Vector3(0.25, 0.06, 3.0)), Vector3(s, y, t)))
        t += 8.0
    # piyodalar o'tish joyi (zebra) — har chorrahada 4 tomonda
    for sx in STREETS:
        for sz in STREETS:
            for side in [-8.0, 8.0]:
                for k in range(-4, 5):
                    var off := k * 1.3
                    xf.append(Transform3D(Basis.from_scale(Vector3(3.0, 0.06, 0.5)), Vector3(sx + side, y, sz + off)))
                    xf.append(Transform3D(Basis.from_scale(Vector3(0.5, 0.06, 3.0)), Vector3(sx + off, y, sz + side)))
    var unit := BoxMesh.new()
    unit.size = Vector3.ONE
    unit.material = _flat_mat(Color(0.93, 0.93, 0.88))
    _multimesh("Markings", unit, xf)

# ---------- kvartallar, binolar ----------
func _make_wall_texture() -> ImageTexture:
    var n := 32
    var img := Image.create(n, n, false, Image.FORMAT_RGBA8)
    img.fill(Color(1, 1, 1, 1))
    for y in range(7, 19):
        for x in range(9, 23):
            img.set_pixel(x, y, Color(0.32, 0.45, 0.6, 1))
    img.generate_mipmaps()
    return ImageTexture.create_from_image(img)

func _build_blocks() -> void:
    var bld := Node3D.new()
    bld.name = "Buildings"
    add_child(bld)
    var tex := _make_wall_texture()
    var sidewalk_mat := _world_mat(Color(0.64, 0.64, 0.62), 0.25)
    var roof_mat := _flat_mat(Color(0.28, 0.27, 0.27))
    var shop_mat := _flat_mat(Color(0.25, 0.24, 0.26))
    var palette := [
        Color(0.93, 0.87, 0.72), Color(0.85, 0.75, 0.6), Color(0.92, 0.92, 0.9),
        Color(0.7, 0.8, 0.85), Color(0.88, 0.7, 0.55), Color(0.75, 0.85, 0.7),
    ]
    var bsize := (STREETS[1] - STREETS[0]) - ROAD_HALF * 2.0   # kvartal o'lchami (48)
    for i in range(STREETS.size() - 1):
        var cx := (STREETS[i] + STREETS[i + 1]) * 0.5
        for j in range(STREETS.size() - 1):
            var cz := (STREETS[j] + STREETS[j + 1]) * 0.5
            # yo'lak (bordyur) — mashina chiqa olmaydi
            var walk := StaticBody3D.new()
            walk.position = Vector3(cx, SIDEWALK_H * 0.5, cz)
            bld.add_child(walk)
            var wcs := CollisionShape3D.new()
            var wbs := BoxShape3D.new()
            wbs.size = Vector3(bsize, SIDEWALK_H, bsize)
            wcs.shape = wbs
            walk.add_child(wcs)
            _box(walk, Vector3(bsize, SIDEWALK_H, bsize), Vector3.ZERO, sidewalk_mat)
            for ox in [-11.0, 11.0]:
                for oz in [-11.0, 11.0]:
                    if rng.randf() < 0.12:
                        continue
                    var w := rng.randf_range(12.0, 19.0)
                    var d := rng.randf_range(12.0, 19.0)
                    var h := rng.randf_range(7.0, 14.0) if rng.randf() < 0.7 else rng.randf_range(16.0, 28.0)
                    var body := StaticBody3D.new()
                    body.position = Vector3(cx + ox, SIDEWALK_H + h * 0.5, cz + oz)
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
                    _box(body, Vector3(w + 0.15, 3.0, d + 0.15), Vector3(0, -h * 0.5 + 1.5, 0), shop_mat)   # pastki qavat
                    _box(body, Vector3(w + 0.6, 0.5, d + 0.6), Vector3(0, h * 0.5 + 0.25, 0), roof_mat)    # tom

# ---------- daraxt va chiroqlar ----------
func _build_trees_and_lights() -> void:
    var tx: Array[Transform3D] = []
    var cx: Array[Transform3D] = []
    var px: Array[Transform3D] = []
    var hx: Array[Transform3D] = []
    var base := SIDEWALK_H
    for s in STREETS:
        for side in [-7.5, 7.5]:
            var t := -EXTENT + 6.0
            while t < EXTENT - 6.0:
                if not _near_street(t, 10.0):
                    for axis in 2:
                        var sc := rng.randf_range(0.8, 1.3)
                        var j := rng.randf_range(-0.6, 0.6)
                        var p := Vector3(t + j, base, s + side) if axis == 0 else Vector3(s + side, base, t + j)
                        var b := Basis.from_scale(Vector3.ONE * sc)
                        tx.append(Transform3D(b, p + Vector3(0, 1.0 * sc, 0)))
                        cx.append(Transform3D(b, p + Vector3(0, 3.2 * sc, 0)))
                t += 14.0
        # ko'cha chiroqlari: yo'lning har ikki tomonida navbatma-navbat
        for side2 in [-6.7, 6.7]:
            var t2 := -137.0 + (14.0 if side2 > 0.0 else 0.0)
            while t2 < EXTENT - 6.0:
                if not _near_street(t2, 12.0):
                    for axis in 2:
                        var p2 := Vector3(t2, base, s + side2) if axis == 0 else Vector3(s + side2, base, t2)
                        px.append(Transform3D(Basis.IDENTITY, p2 + Vector3(0, 3.0, 0)))
                        hx.append(Transform3D(Basis.IDENTITY, p2 + Vector3(0, 6.05, 0)))
                t2 += 28.0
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
    var pole := CylinderMesh.new()
    pole.top_radius = 0.07
    pole.bottom_radius = 0.1
    pole.height = 6.0
    pole.radial_segments = 6
    pole.material = _flat_mat(Color(0.3, 0.3, 0.32))
    var head := BoxMesh.new()
    head.size = Vector3(0.7, 0.15, 0.35)
    head.material = _flat_mat(Color(0.9, 0.9, 0.8))
    _multimesh("TreeTrunks", trunk, tx)
    _multimesh("TreeCrowns", crown, cx)
    _multimesh("LightPoles", pole, px)
    _multimesh("LightHeads", head, hx)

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
