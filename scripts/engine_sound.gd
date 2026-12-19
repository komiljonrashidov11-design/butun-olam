extends AudioStreamPlayer
## Dvigatel tovushi: tayyor fayl o'rniga kodda yasalgan takrorlanuvchi ton.
## Tezlikka qarab balandligi o'zgaradi, 4 ta uzatma bor.

const RATE := 11025
const GEARS := [0.0, 5.0, 9.0, 13.0, 17.5]
var car: Node
var _pitch := 1.0

func _ready() -> void:
    car = get_parent()
    if AudioServer.get_bus_index("SFX") != -1:
        bus = &"SFX"
    stream = _make_stream()
    volume_db = -9.0
    pitch_scale = 1.0
    play()

func _make_stream() -> AudioStreamWAV:
    var n := RATE
    var data := PackedByteArray()
    data.resize(n * 2)
    var rng := RandomNumberGenerator.new()
    rng.seed = 11
    var f0 := 55.0    # 1 soniyada butun davr — uzilishsiz takrorlanadi
    var harm := [[1, 1.0], [2, 0.85], [3, 0.55], [4, 0.4], [6, 0.25], [8, 0.15]]
    for i in n:
        var t := float(i) / RATE
        var v := 0.0
        for h in harm:
            v += float(h[1]) * sin(TAU * f0 * float(h[0]) * t)
        v = tanh(v * 0.9) * 0.55 + rng.randf_range(-0.04, 0.04)
        data.encode_s16(i * 2, int(clampf(v, -1.0, 1.0) * 30000.0))
    var w := AudioStreamWAV.new()
    w.format = AudioStreamWAV.FORMAT_16_BITS
    w.mix_rate = RATE
    w.stereo = false
    w.loop_mode = AudioStreamWAV.LOOP_FORWARD
    w.loop_begin = 0
    w.loop_end = n
    w.data = data
    return w

func _process(delta: float) -> void:
    var s := absf(float(car.current_speed))
    var g := 0
    while g < GEARS.size() - 2 and s > GEARS[g + 1]:
        g += 1
    var frac := clampf((s - GEARS[g]) / (GEARS[g + 1] - GEARS[g]), 0.0, 1.0)
    var thr := absf(float(car.throttle_amount))
    var target := 0.9 + 1.2 * frac - (1.0 - thr) * 0.12
    _pitch = lerpf(_pitch, target, 1.0 - exp(-8.0 * delta))
    pitch_scale = clampf(_pitch, 0.5, 3.5)
    volume_db = lerpf(volume_db, -13.0 + thr * 5.0 + clampf(s / 17.0, 0.0, 1.0) * 3.0, 1.0 - exp(-5.0 * delta))
