extends AudioStreamPlayer
## Menyu/o'yin musiqasi: tayyor fayl yo'q, kodda yasaladi (alohida oqimda, qotmaydi).

const RATE := 11025
const BPM := 104.0
var _thread := Thread.new()

func _ready() -> void:
    bus = &"Music"
    _thread.start(_worker)

func _worker() -> void:
    var s := _build()
    call_deferred("_done", s)

func _done(s: AudioStreamWAV) -> void:
    _thread.wait_to_finish()
    stream = s
    play()

func _add(buf: PackedFloat32Array, start: float, dur: float, f: float, amp: float, kind: int, decay: float) -> void:
    var i0 := int(start * RATE)
    var cnt := int(dur * RATE)
    for k in cnt:
        var idx := i0 + k
        if idx >= buf.size():
            break
        var t := float(k) / RATE
        var ph := fposmod(f * t, 1.0)
        var w := 0.0
        if kind == 0:
            w = sin(TAU * ph)
        elif kind == 1:
            w = ph * 2.0 - 1.0
        else:
            w = 1.0 if ph < 0.5 else -1.0
        var env := clampf(minf(t / 0.01, (dur - t) / 0.02), 0.0, 1.0)
        buf[idx] += w * amp * exp(-t * decay) * env

func _kick(buf: PackedFloat32Array, start: float) -> void:
    var i0 := int(start * RATE)
    for k in int(0.16 * RATE):
        var idx := i0 + k
        if idx >= buf.size():
            break
        var t := float(k) / RATE
        buf[idx] += sin(TAU * (45.0 * t + 3.6 * (1.0 - exp(-30.0 * t)))) * exp(-t * 20.0) * 0.55

func _hat(buf: PackedFloat32Array, start: float, rng: RandomNumberGenerator) -> void:
    var i0 := int(start * RATE)
    for k in int(0.05 * RATE):
        var idx := i0 + k
        if idx >= buf.size():
            break
        var t := float(k) / RATE
        buf[idx] += rng.randf_range(-1.0, 1.0) * exp(-t * 90.0) * 0.12

func _build() -> AudioStreamWAV:
    var beat := 60.0 / BPM
    var beats := 16
    var n := int(beat * beats * RATE)
    var buf := PackedFloat32Array()
    buf.resize(n)
    var roots := [55.0, 43.65, 65.41, 49.0]
    var chords := [[220.0, 261.63, 329.63], [174.61, 220.0, 261.63], [261.63, 329.63, 392.0], [196.0, 246.94, 293.66]]
    var rng := RandomNumberGenerator.new()
    rng.seed = 5
    for b in beats:
        var ci := b / 4
        var t0 := b * beat
        _kick(buf, t0)
        _hat(buf, t0 + beat * 0.5, rng)
        _add(buf, t0, beat * 0.48, float(roots[ci]), 0.2, 1, 5.0)
        _add(buf, t0 + beat * 0.5, beat * 0.45, float(roots[ci]) * 2.0, 0.12, 1, 6.0)
        var ch: Array = chords[ci]
        _add(buf, t0, beat * 0.4, float(ch[(b * 2) % 3]) * 2.0, 0.07, 2, 8.0)
        _add(buf, t0 + beat * 0.5, beat * 0.4, float(ch[(b * 2 + 1) % 3]) * 2.0, 0.07, 2, 8.0)
        if b % 4 == 0:
            for f in ch:
                _add(buf, t0, beat * 4.0, float(f), 0.045, 0, 0.3)
    var peak := 0.0
    for i in n:
        peak = maxf(peak, absf(buf[i]))
    var gain := 0.75 / maxf(peak, 0.001)
    var data := PackedByteArray()
    data.resize(n * 2)
    for i in n:
        data.encode_s16(i * 2, int(clampf(buf[i] * gain, -1.0, 1.0) * 32000.0))
    var w := AudioStreamWAV.new()
    w.format = AudioStreamWAV.FORMAT_16_BITS
    w.mix_rate = RATE
    w.stereo = false
    w.loop_mode = AudioStreamWAV.LOOP_FORWARD
    w.loop_begin = 0
    w.loop_end = n
    w.data = data
    return w

func _exit_tree() -> void:
    if _thread.is_started():
        _thread.wait_to_finish()
