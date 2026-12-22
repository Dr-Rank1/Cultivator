extends Node

## Crash-safe save facade. Owns disk I/O; sim stays free of paths.

const SAVE_DIR: String = "user://saves"

var store: SaveStore
var autosave_seconds: float = 30.0
var _elapsed: float = 0.0


func _ready() -> void:
	store = SaveStore.new(DiskSaveFs.new(), SAVE_DIR)
	var content: ContentDB = ContentDB.new()
	content.load_from_dir()
	autosave_seconds = content.tuning_float("autosave_seconds", 30.0)


func write_state(state: GameState) -> bool:
	var ok: bool = store.write_state(state)
	if not ok:
		EventBus.save_message.emit(store.last_message_key)
	return ok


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
	write_state(Game.sim.snapshot())
