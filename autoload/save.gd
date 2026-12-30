extends Node

## Crash-safe save facade. Owns disk I/O; sim stays free of paths.

const SAVE_DIR: String = "user://saves"

var store: SaveStore
var autosave_seconds: float = 30.0
var _elapsed: float = 0.0


func _ready() -> void:
	store = SaveStore.new(DiskSaveFs.new(), SAVE_DIR)
	var tuning: Variant = JSON.parse_string(
		FileAccess.get_file_as_string("res://data/tuning/core.json")
	)
	if typeof(tuning) == TYPE_DICTIONARY:
		autosave_seconds = float((tuning as Dictionary).get("autosave_seconds", 30.0))


func write_state(state: GameState) -> bool:
	var ok: bool = store.write_state(state)
	if not ok:
		EventBus.save_message.emit(store.last_message_key)
	return ok


func export_text() -> String:
	if Game == null or Game.sim == null:
		return ""
	return store.export_text(Game.snapshot())


func import_text(text: String) -> Variant:
	return store.import_text(text)


func delete_save() -> void:
	store.delete_all()


func load_state() -> Variant:
	var loaded: Variant = store.load_state()
	if store.last_message_key != "":
		EventBus.save_message.emit(store.last_message_key)
	return loaded


func tick_autosave(delta: float, state: GameState) -> void:
	_elapsed += delta
	if _elapsed >= autosave_seconds:
		_elapsed = 0.0
		write_state(state)


func _notification(what: int) -> void:
	if (
		what == NOTIFICATION_WM_CLOSE_REQUEST
		or what == NOTIFICATION_APPLICATION_PAUSED
		or what == NOTIFICATION_APPLICATION_FOCUS_OUT
		or what == NOTIFICATION_WM_GO_BACK_REQUEST
	):
		_save_if_running()


func _save_if_running() -> void:
	if Game == null or Game.sim == null:
		return
	write_state(Game.snapshot())
