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
var show_offline: bool = false
var offline_seconds: float = 0.0
var offline_qi: float = 0.0
var offline_years: float = 0.0


func _ready() -> void:
	catalog = I18nCatalog.new()
	catalog.load_csv()
	if catalog.load_error == "":
		_install_translations()
	content = ContentDB.new()
	content.load_from_dir()
	var clock: SystemClock = SystemClock.new()
	var rng: SimRng = SimRng.new(int(Time.get_unix_time_from_system()))
	sim = GameSim.new(rng, clock, content)
	var loaded: Variant = Save.load_state()
	if loaded != null:
		did_load_save = true
		sim.load_state(loaded)
		if sim.state.root_tier == "":
			sim.prepare_new_life()
		if sim.state.life_started:
			var qi_before: float = sim.state.qi
			var age_before: float = sim.state.age_years
			offline_seconds = sim.apply_offline()
			offline_qi = sim.state.qi - qi_before
			offline_years = sim.state.age_years - age_before
			show_offline = offline_seconds >= 1.0
	else:
		sim.prepare_new_life()
	_drain_events()


func _process(delta: float) -> void:
	if sim == null:
		return
	sim.process_frame(delta)
	_drain_events()
	Save.tick_autosave(delta, sim.snapshot())


func dismiss_offline() -> void:
	show_offline = false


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
