extends Node

## UI, combat, and ambient cues. Missing files stay silent.

var _sfx: AudioStreamPlayer
var _music: AudioStreamPlayer
var _ambient: AudioStreamPlayer


func _ready() -> void:
	_sfx = _make_player()
	_music = _make_player()
	_ambient = _make_player()
	_apply_volumes()


func play_ui(cue: String) -> void:
	_play(_sfx, _path_for(cue), Settings.sfx_volume)


func play_music(cue: String) -> void:
	_play(_music, _path_for(cue), Settings.music_volume)
	_loop(_music)


func play_ambient(region_id: String) -> void:
	_play(_ambient, "res://assets/audio/ambient_%s.wav" % region_id, Settings.music_volume)
	_loop(_ambient)


func stop_ambient() -> void:
	if _ambient != null:
		_ambient.stop()


func refresh_volumes() -> void:
	_apply_volumes()


func _make_player() -> AudioStreamPlayer:
	var player: AudioStreamPlayer = AudioStreamPlayer.new()
	add_child(player)
	return player


func _play(player: AudioStreamPlayer, path: String, volume: float) -> void:
	path = _existing(path)
	if player == null or path == "":
		return
	player.stream = load(path) as AudioStream
	player.volume_db = linear_to_db(clampf(Settings.master_volume * volume, 0.0001, 1.0))
	player.play()


func _path_for(cue: String) -> String:
	var paths: Dictionary = {
		"click": "res://assets/audio/ui_click.ogg",
		"ui": "res://assets/audio/ui_click.ogg",
		"confirm": "res://assets/audio/ui_confirm.ogg",
		"back": "res://assets/audio/ui_back.ogg",
		"hit": "res://assets/audio/hit.wav",
		"guard": "res://assets/audio/guard.wav",
		"parry": "res://assets/audio/parry.wav",
		"pill": "res://assets/audio/pill.wav",
		"thunder": "res://assets/audio/thunder.wav",
		"tribulation": "res://assets/audio/music_tribulation.wav",
		"furnace": "res://assets/audio/furnace.wav",
		"explore": "res://assets/audio/music_explore.wav",
		"combat": "res://assets/audio/music_combat.wav",
	}
	return str(paths.get(cue, "res://assets/audio/ui_click.ogg"))


func _loop(player: AudioStreamPlayer) -> void:
	if player == null or player.stream == null:
		return
	if player.stream is AudioStreamWAV:
		(player.stream as AudioStreamWAV).loop_mode = AudioStreamWAV.LOOP_FORWARD
	elif player.stream is AudioStreamOggVorbis:
		(player.stream as AudioStreamOggVorbis).loop = true


func _existing(path: String) -> String:
	if path != "" and ResourceLoader.exists(path):
		return path
	if path.ends_with(".ogg"):
		var wav: String = path.replace(".ogg", ".wav")
		if ResourceLoader.exists(wav):
			return wav
	elif path.ends_with(".wav"):
		var ogg: String = path.replace(".wav", ".ogg")
		if ResourceLoader.exists(ogg):
			return ogg
	return ""


func _apply_volumes() -> void:
	if _sfx != null:
		_sfx.volume_db = linear_to_db(
			clampf(Settings.master_volume * Settings.sfx_volume, 0.0001, 1.0)
		)
	if _music != null:
		_music.volume_db = linear_to_db(
			clampf(Settings.master_volume * Settings.music_volume, 0.0001, 1.0)
		)
	if _ambient != null:
		_ambient.volume_db = linear_to_db(
			clampf(Settings.master_volume * Settings.music_volume, 0.0001, 1.0)
		)
