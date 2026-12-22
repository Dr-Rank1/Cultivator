extends Node

## Owns the live sim. UI reads state and sends commands.


class SystemClock:
	extends SimClock

	func unix_seconds() -> float:
		return Time.get_unix_time_from_system()

	func monotonic_seconds() -> float:
		return float(Time.get_ticks_msec()) / 1000.0


var sim: GameSim
var content: ContentDB
var catalog: I18nCatalog
var version_text: String = "0.1.0"
var did_load_save: bool = false


func _ready() -> void:
	catalog = I18nCatalog.new()
	catalog.load_csv()
	if catalog.load_error == "":
		_install_translations()
	content = ContentDB.new()
	content.load_from_dir()
	var clock: SystemClock = SystemClock.new()
	var rng: SimRng = SimRng.new(1)
	sim = GameSim.new(rng, clock, content)
	var loaded: Variant = Save.load_state()
	if loaded != null:
		did_load_save = true
		sim.load_state(loaded)
		sim.apply_offline()
	_drain_events()


func _process(delta: float) -> void:
	if sim == null:
		return
	sim.process_frame(delta)
	_drain_events()
	Save.tick_autosave(delta, sim.snapshot())


func send(command: SimCommand) -> SimResult:
	var result: SimResult = sim.apply_command(command)
	_drain_events()
	return result


func _drain_events() -> void:
	var drained: Array[SimEvent] = sim.events.drain()
	for event: SimEvent in drained:
		EventBus.sim_event.emit(event)


func _notification(what: int) -> void:
	if what == NOTIFICATION_EXIT_TREE:
		_save_now()


func _save_now() -> void:
	if sim == null:
		return
	Save.write_state(sim.snapshot())


func _install_translations() -> void:
	var translation: Translation = Translation.new()
	translation.locale = "en"
	for key: String in catalog.keys.keys():
		translation.add_message(key, str(catalog.keys[key]))
	TranslationServer.add_translation(translation)
	TranslationServer.set_locale("en")
