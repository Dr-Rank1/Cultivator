extends Node

## Owns the live sim. UI reads state and sends commands.


class SystemClock:
	extends SimClock

	func unix_seconds() -> float:
		return Time.get_unix_time_from_system()

	func monotonic_seconds() -> float:
		return float(Time.get_ticks_msec()) / 1000.0


const DEFAULT_LOADOUT: Array[String] = ["basic_strike", "cinder_palm", "stone_fist", "iron_needle"]

var sim: GameSim
var content: ContentDB
var catalog: I18nCatalog
var version_text: String = "0.1.0"
var did_load_save: bool = false
var show_offline: bool = false
var offline_seconds: float = 0.0
var offline_qi: float = 0.0
var offline_years: float = 0.0
var combat: CombatSim
var combat_paused: bool = false
var combat_auto: bool = false
var combat_seed: int = 1
var hit_stop_frames: int = 0

var _combat_pipeline: TickPipeline = TickPipeline.new()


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
	if combat != null:
		_tick_combat(delta)
	else:
		sim.process_frame(delta)
		_drain_events()
	Save.tick_autosave(delta, sim.snapshot())


func dismiss_offline() -> void:
	show_offline = false


func send(command: SimCommand) -> SimResult:
	var result: SimResult = sim.apply_command(command)
	_drain_events()
	return result


func start_duel(enemy_id: String, seed_value: int = 0) -> void:
	combat_seed = seed_value if seed_value != 0 else int(Time.get_ticks_msec())
	combat = CombatSim.new(SimRng.new(combat_seed), content)
	var realm_id: String = "body_tempering"
	if sim != null and sim.state.life_started:
		realm_id = sim.state.realm_id
	combat.start(enemy_id, DEFAULT_LOADOUT, realm_id, Settings.timing_assist)
	combat_paused = false
	combat_auto = false
	hit_stop_frames = 0
	_combat_pipeline = TickPipeline.new()


func send_combat(kind: String, payload: Dictionary = {}) -> SimResult:
	if combat == null:
		return SimResult.fail("error.unknown_command")
	return combat.apply_command(kind, payload)


func end_duel() -> void:
	if combat != null and combat.state.outcome == "victory" and sim != null:
		_grant_loot(combat.state.loot_item, combat.state.loot_amount)
	combat = null
	combat_paused = false
	combat_auto = false
	hit_stop_frames = 0


func _tick_combat(delta: float) -> void:
	if combat == null or combat_paused:
		return
	if hit_stop_frames > 0:
		hit_stop_frames -= 1
		return
	var ticks: int = _combat_pipeline.consume(delta)
	for _i: int in ticks:
		if combat == null or combat.state.outcome != "ongoing":
			return
		if Settings.auto_guard and combat.state.telegraph_left > 0:
			combat.apply_command("guard_on")
		elif Settings.auto_guard and combat.state.telegraph_left <= 0:
			combat.apply_command("guard_off")
		if combat_auto:
			CombatPolicy.act(combat, "auto")
		combat.tick()


func _grant_loot(item_id: String, amount: float) -> void:
	if amount <= 0.0:
		return
	if item_id == "stones":
		sim.state.stones += amount
	elif item_id == "herbs":
		sim.state.herbs += amount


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
