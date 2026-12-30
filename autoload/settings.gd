extends Node

## Local settings. No accounts.

const PATH: String = "user://settings.cfg"

var chinese_units: bool = false
var master_volume: float = 1.0
var music_volume: float = 1.0
var sfx_volume: float = 1.0
var timing_assist: bool = false
var auto_guard: bool = false
var reduced_motion: bool = false
var haptics_off: bool = false
var large_text: bool = false
var fx_high: bool = true
var quality: String = "medium"
var tilt: bool = false


func _ready() -> void:
	load_from_disk()


func load_from_disk() -> void:
	var cfg: ConfigFile = ConfigFile.new()
	if cfg.load(PATH) != OK:
		return
	chinese_units = bool(cfg.get_value("play", "chinese_units", false))
	master_volume = float(cfg.get_value("play", "master_volume", 1.0))
	music_volume = float(cfg.get_value("play", "music_volume", 1.0))
	sfx_volume = float(cfg.get_value("play", "sfx_volume", 1.0))
	timing_assist = bool(cfg.get_value("play", "timing_assist", false))
	auto_guard = bool(cfg.get_value("play", "auto_guard", false))
	reduced_motion = bool(cfg.get_value("play", "reduced_motion", false))
	haptics_off = bool(cfg.get_value("play", "haptics_off", false))
	large_text = bool(cfg.get_value("play", "large_text", false))
	fx_high = bool(cfg.get_value("play", "fx_high", true))
	quality = str(cfg.get_value("play", "quality", "medium" if fx_high else "low"))
	tilt = bool(cfg.get_value("play", "tilt", false))


func save_to_disk() -> void:
	var cfg: ConfigFile = ConfigFile.new()
	cfg.set_value("play", "chinese_units", chinese_units)
	cfg.set_value("play", "master_volume", master_volume)
	cfg.set_value("play", "music_volume", music_volume)
	cfg.set_value("play", "sfx_volume", sfx_volume)
	cfg.set_value("play", "timing_assist", timing_assist)
	cfg.set_value("play", "auto_guard", auto_guard)
	cfg.set_value("play", "reduced_motion", reduced_motion)
	cfg.set_value("play", "haptics_off", haptics_off)
	cfg.set_value("play", "large_text", large_text)
	cfg.set_value("play", "fx_high", fx_high)
	cfg.set_value("play", "quality", quality)
	cfg.set_value("play", "tilt", tilt)
	cfg.save(PATH)


func set_quality(level: String) -> void:
	quality = level
	fx_high = level != "low"


func font_size(base: int) -> int:
	if large_text:
		return int(round(float(base) * 1.5))
	return base
