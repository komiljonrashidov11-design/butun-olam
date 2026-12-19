extends Node
## Autoload "Settings": til, tarjimalar, ovoz, grafika, boshqaruv sozlamalari (ConfigFile).

signal language_changed

const CFG_PATH := "user://settings.cfg"
const LANGS := ["uz", "ru", "en"]
const LANG_NATIVE := {"uz": "O'zbek tili", "ru": "Русский", "en": "English"}

var language := "uz"
var language_chosen := false
var music_vol := 0.6
var sfx_vol := 0.8
var quality := 1            # 0 past, 1 o'rta, 2 yuqori
var button_scale := 1.0
var button_opacity := 0.75
var steer_sens := 1.0

var music_player: AudioStreamPlayer
var click_player: AudioStreamPlayer

const T := {
    "uz": {
        "start": "BOSHLASH", "settings": "SOZLAMALAR", "language": "TIL", "quit": "CHIQISH",
        "back": "ORQAGA", "save": "SAQLASH", "saved": "Saqlandi!", "choose_lang": "TILNI TANLANG",
        "music": "Musiqa ovozi", "sfx": "O'yin ovozi", "graphics": "Grafika sifati",
        "q_low": "Past", "q_mid": "O'rta", "q_high": "Yuqori", "controls": "BOSHQARUV",
        "btn_size": "Tugmalar o'lchami", "btn_opacity": "Tugmalar shaffofligi", "steer": "Rul sezgirligi",
        "s_small": "Kichik", "s_mid": "O'rta", "s_large": "Katta", "audio": "OVOZ", "gfx": "GRAFIKA",
        "loading": "Yuklanmoqda...", "m_unit": "m", "kmh": "km/soat", "som": "so'm",
        "m_pickup": "Yo'lovchini oling", "m_drop": "Manzilga boring",
        "m_new": "Yangi yo'lovchi!", "m_in": "Yo'lovchi o'tirdi!",
        "paused": "PAUZA", "resume": "DAVOM ETISH", "to_menu": "BOSH MENYU",
    },
    "ru": {
        "start": "ИГРАТЬ", "settings": "НАСТРОЙКИ", "language": "ЯЗЫК", "quit": "ВЫХОД",
        "back": "НАЗАД", "save": "СОХРАНИТЬ", "saved": "Сохранено!", "choose_lang": "ВЫБЕРИТЕ ЯЗЫК",
        "music": "Громкость музыки", "sfx": "Громкость игры", "graphics": "Качество графики",
        "q_low": "Низкое", "q_mid": "Среднее", "q_high": "Высокое", "controls": "УПРАВЛЕНИЕ",
        "btn_size": "Размер кнопок", "btn_opacity": "Прозрачность кнопок", "steer": "Чувствительность руля",
        "s_small": "Малые", "s_mid": "Средние", "s_large": "Большие", "audio": "ЗВУК", "gfx": "ГРАФИКА",
        "loading": "Загрузка...", "m_unit": "м", "kmh": "км/ч", "som": "сум",
        "m_pickup": "Заберите пассажира", "m_drop": "Отвезите пассажира",
        "m_new": "Новый пассажир!", "m_in": "Пассажир в машине!",
        "paused": "ПАУЗА", "resume": "ПРОДОЛЖИТЬ", "to_menu": "ГЛАВНОЕ МЕНЮ",
    },
    "en": {
        "start": "START", "settings": "SETTINGS", "language": "LANGUAGE", "quit": "EXIT",
        "back": "BACK", "save": "SAVE", "saved": "Saved!", "choose_lang": "CHOOSE LANGUAGE",
        "music": "Music volume", "sfx": "Game volume", "graphics": "Graphics quality",
        "q_low": "Low", "q_mid": "Medium", "q_high": "High", "controls": "CONTROLS",
        "btn_size": "Button size", "btn_opacity": "Button opacity", "steer": "Steering sensitivity",
        "s_small": "Small", "s_mid": "Medium", "s_large": "Large", "audio": "AUDIO", "gfx": "GRAPHICS",
        "loading": "Loading...", "m_unit": "m", "kmh": "km/h", "som": "UZS",
        "m_pickup": "Pick up the passenger", "m_drop": "Take them to the destination",
        "m_new": "New passenger!", "m_in": "Passenger on board!",
        "paused": "PAUSED", "resume": "RESUME", "to_menu": "MAIN MENU",
    },
}

func t(key: String) -> String:
    var d: Dictionary = T[language]
    if d.has(key):
        return d[key]
    var en: Dictionary = T["en"]
    return en.get(key, key)

func _ready() -> void:
    process_mode = Node.PROCESS_MODE_ALWAYS
    get_tree().quit_on_go_back = false      # Android "orqaga" tugmasini o'zimiz boshqaramiz
    load_settings()
    _ensure_bus("Music")
    _ensure_bus("SFX")
    apply_audio()
    music_player = AudioStreamPlayer.new()
    music_player.set_script(load("res://scripts/music_gen.gd"))
    add_child(music_player)
    click_player = AudioStreamPlayer.new()
    click_player.bus = &"SFX"
    click_player.stream = _make_click()
    add_child(click_player)

func _ensure_bus(bus_name: String) -> void:
    if AudioServer.get_bus_index(bus_name) == -1:
        AudioServer.add_bus()
        var i := AudioServer.bus_count - 1
        AudioServer.set_bus_name(i, bus_name)
        AudioServer.set_bus_send(i, "Master")

func _make_click() -> AudioStreamWAV:
    var rate := 22050
    var n := int(rate * 0.07)
    var data := PackedByteArray()
    data.resize(n * 2)
    for i in n:
        var tt := float(i) / rate
        var v := sin(TAU * 1500.0 * tt) * exp(-tt * 60.0) * 0.5
        data.encode_s16(i * 2, int(v * 30000.0))
    var w := AudioStreamWAV.new()
    w.format = AudioStreamWAV.FORMAT_16_BITS
    w.mix_rate = rate
    w.data = data
    return w

func play_click() -> void:
    if click_player:
        click_player.play()

func apply_audio() -> void:
    _set_bus("Music", music_vol)
    _set_bus("SFX", sfx_vol)

func _set_bus(bus_name: String, v: float) -> void:
    var i := AudioServer.get_bus_index(bus_name)
    if i == -1:
        return
    AudioServer.set_bus_volume_db(i, linear_to_db(maxf(v, 0.0001)))
    AudioServer.set_bus_mute(i, v <= 0.001)

func set_language(code: String) -> void:
    if not LANGS.has(code):
        return
    language = code
    language_chosen = true
    save()
    language_changed.emit()

func apply_graphics(root: Node) -> void:
    var vp := root.get_viewport()
    vp.msaa_3d = Viewport.MSAA_2X if quality >= 2 else Viewport.MSAA_DISABLED
    var sun := root.get_node_or_null("DirectionalLight3D") as DirectionalLight3D
    if sun:
        sun.shadow_enabled = quality >= 1
        sun.directional_shadow_max_distance = 50.0 if quality == 1 else 90.0
    var we := root.get_node_or_null("WorldEnvironment") as WorldEnvironment
    if we and we.environment:
        we.environment.fog_enabled = quality >= 1
    var cam := root.get_node_or_null("Car/Camera3D") as Camera3D
    if cam:
        cam.far = [180.0, 320.0, 500.0][quality]

func load_settings() -> void:
    var cfg := ConfigFile.new()
    if cfg.load(CFG_PATH) != OK:
        return
    var lang: String = cfg.get_value("general", "language", "")
    if LANGS.has(lang):
        language = lang
        language_chosen = true
    music_vol = clampf(float(cfg.get_value("audio", "music", music_vol)), 0.0, 1.0)
    sfx_vol = clampf(float(cfg.get_value("audio", "sfx", sfx_vol)), 0.0, 1.0)
    quality = clampi(int(cfg.get_value("graphics", "quality", quality)), 0, 2)
    button_scale = clampf(float(cfg.get_value("controls", "button_scale", button_scale)), 0.6, 1.6)
    button_opacity = clampf(float(cfg.get_value("controls", "button_opacity", button_opacity)), 0.2, 1.0)
    steer_sens = clampf(float(cfg.get_value("controls", "steer_sens", steer_sens)), 0.4, 1.8)

func save() -> void:
    var cfg := ConfigFile.new()
    if language_chosen:
        cfg.set_value("general", "language", language)
    cfg.set_value("audio", "music", music_vol)
    cfg.set_value("audio", "sfx", sfx_vol)
    cfg.set_value("graphics", "quality", quality)
    cfg.set_value("controls", "button_scale", button_scale)
    cfg.set_value("controls", "button_opacity", button_opacity)
    cfg.set_value("controls", "steer_sens", steer_sens)
    cfg.save(CFG_PATH)
