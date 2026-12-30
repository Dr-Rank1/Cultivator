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
var version_text: String = str(ProjectSettings.get_setting("application/config/version", ""))
var did_load_save: bool = false
var show_offline: bool = false
var offline_seconds: float = 0.0
var offline_qi: float = 0.0
var offline_years: float = 0.0
var combat: CombatSim
var combat_paused: bool = false
var combat_auto: bool = false
var combat_seed: int = 1
var duel_loot: Dictionary = {}
var hit_stop_frames: int = 0
var tribulation: TribulationSim
var tribulation_seed: int = 1
var last_tribulation_outcome: String = ""
var last_tribulation_score: float = 0.0

var _combat_pipeline: TickPipeline = TickPipeline.new()
var _tribulation_pipeline: TickPipeline = TickPipeline.new()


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
			_restore_tribulation()
			if tribulation == null:
				_catch_up_offline()
	else:
		sim.prepare_new_life()
	DaoTree.apply(sim.state, content)
	GameSession.refresh_mandates()
	_drain_events()


func _process(delta: float) -> void:
	if sim == null:
		return
	if tribulation != null:
		_tick_tribulation(delta)
	elif combat != null:
		_tick_combat(delta)
	else:
		sim.process_frame(delta)
		_drain_events()
	Save.tick_autosave(delta, snapshot())


func dismiss_offline() -> void:
	show_offline = false
	if sim != null:
		sim.state.cave_notice = ""
		SpiritPuppet.clear_report(sim.state)


func send(command: SimCommand) -> SimResult:
	var result: SimResult = sim.apply_command(command)
	_drain_events()
	if (
		result.ok
		and (
			CaveFlow.owns(command.kind)
			or SectFlow.owns(command.kind)
			or RealmFlow.owns(command.kind)
			or MetaFlow.owns(command.kind)
			or command.kind == "karmic_return"
		)
	):
		Save.write_state(snapshot())
	return result


func start_duel(enemy_id: String, seed_value: int = 0) -> void:
	combat_seed = seed_value if seed_value != 0 else int(Time.get_ticks_msec())
	combat = CombatSim.new(SimRng.new(combat_seed), content)
	var realm_id: String = "body_tempering"
	if sim != null and sim.state.life_started:
		realm_id = sim.state.realm_id
	combat.start(enemy_id, combat_loadout(), realm_id, Settings.timing_assist)
	combat_auto = false
	if sim != null:
		ItemMods.apply_combat(combat, sim.state, content)
		RealmCombat.apply(combat, sim.state, content)
		combat_auto = RealmCombat.resume(combat, sim.state, content)
	duel_loot = {}
	combat_paused = false
	hit_stop_frames = 0
	_combat_pipeline = TickPipeline.new()
	Audio.play_music("combat")


func combat_loadout() -> Array[String]:
	return Loadout.starters(content) if sim == null else Loadout.active(sim.state, content)


func send_combat(kind: String, payload: Dictionary = {}) -> SimResult:
	if combat == null:
		return SimResult.fail("error.unknown_command")
	return combat.apply_command(kind, payload)


func snapshot() -> GameState:
	var state: GameState = sim.snapshot()
	RealmCombat.keep(combat, state, combat_auto)
	if tribulation != null and tribulation.state.outcome == "ongoing":
		state.tribulation = tribulation.state.to_dict()
	else:
		state.tribulation = {}
	return state


func start_tribulation(loadout: Dictionary) -> SimResult:
	if sim == null:
		return SimResult.fail("ui.break_no_life")
	var block: String = TribulationPrep.block_key(sim.state, content)
	if block != "":
		return SimResult.fail(block)
	var spent: Dictionary = TribulationPrep.build_prep(sim.state, loadout, Settings.timing_assist)
	TribulationPrep.spend(sim.state, content, spent)
	tribulation_seed = int(Time.get_ticks_msec())
	tribulation = TribulationSim.new(SimRng.new(tribulation_seed), content)
	tribulation.start(sim.state.realm_id, spent)
	sim.state.tribulation = tribulation.state.to_dict()
	last_tribulation_outcome = ""
	last_tribulation_score = 0.0
	_tribulation_pipeline = TickPipeline.new()
	Audio.play_music("tribulation")
	return SimResult.success()


func send_tribulation(kind: String, payload: Dictionary = {}) -> SimResult:
	if tribulation == null:
		return SimResult.fail("error.unknown_command")
	return tribulation.apply_command(kind, payload)


func finish_tribulation() -> void:
	if tribulation == null or tribulation.state.outcome == "ongoing":
		return
	last_tribulation_outcome = tribulation.state.outcome
	last_tribulation_score = tribulation.state.score
	TribulationResolve.apply(sim.state, content, last_tribulation_outcome)
	TutorialFlow.advance(sim.state, content, "rain")
	Achievements.evaluate(sim.state, content)
	Honors.observe(sim.state, content, sim.events)
	tribulation = null
	Save.write_state(snapshot())
	Audio.play_music("explore")


func _restore_tribulation() -> void:
	if sim.state.tribulation.is_empty():
		return
	tribulation = TribulationSim.new(SimRng.new(sim.state.seed), content)
	tribulation.restore(sim.state.tribulation)
	if tribulation.state.outcome != "ongoing":
		tribulation = null
		sim.state.tribulation = {}
		return
	_tribulation_pipeline = TickPipeline.new()


func _tick_tribulation(delta: float) -> void:
	if tribulation == null or combat_paused:
		return
	var ticks: int = _tribulation_pipeline.consume(delta)
	for _i: int in ticks:
		if tribulation == null or tribulation.state.outcome != "ongoing":
			return
		tribulation.tick()
	if tribulation != null and ticks > 0:
		sim.state.tribulation = tribulation.state.to_dict()


## Grants the outcome once, so the result panel shows what was received.
func settle_duel() -> void:
	if combat == null or sim == null or not duel_loot.is_empty():
		return
	var victory: bool = combat.state.outcome == "victory"
	if sim.state.pending_fight != "":
		if RealmFlow.in_fight(sim.state) and combat.state.player.max_hp > 0.0:
			sim.state.realm_run["hp_ratio"] = combat.state.player.hp / combat.state.player.max_hp
		duel_loot = send(SimCommand.new("finish_fight", {"victory": victory})).data
		Save.write_state(snapshot())
	elif victory and combat.state.loot_amount > 0.0:
		LootRoll.grant(sim.state, combat.state.loot_item, combat.state.loot_amount)
		duel_loot = {"item": combat.state.loot_item, "amount": combat.state.loot_amount}
	if duel_loot.is_empty():
		duel_loot = {"action": "fight_end"}


func end_duel() -> void:
	settle_duel()
	combat = null
	combat_paused = false
	combat_auto = false
	hit_stop_frames = 0
	Audio.play_music("explore")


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
		combat.tune().set_auto(combat.state.player, combat_auto)
		if combat_auto:
			CombatPolicy.act(combat, "auto")
		combat.tick()


func _drain_events() -> void:
	if sim.events.size() == 0:
		return
	var drained: Array[SimEvent] = sim.events.drain()
	for event: SimEvent in drained:
		if event.kind == "offline_applied" and bool(event.payload.get("show", false)):
			GameSession.welcome = event.payload
		EventBus.sim_event.emit(event)


func _catch_up_offline() -> void:
	if sim == null or not sim.state.life_started:
		return
	var qi_before: float = sim.state.qi
	var age_before: float = sim.state.age_years
	offline_seconds = sim.apply_offline()
	offline_qi = sim.state.qi - qi_before
	offline_years = sim.state.age_years - age_before
	show_offline = offline_seconds >= 1.0 or sim.state.cave_notice != ""


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_RESUMED or what == NOTIFICATION_APPLICATION_FOCUS_IN:
		if tribulation == null and combat == null:
			_catch_up_offline()
	if what == NOTIFICATION_EXIT_TREE:
		_save_now()


func _save_now() -> void:
	if sim == null:
		return
	Save.write_state(snapshot())


func _install_translations() -> void:
	var translation: Translation = Translation.new()
	translation.locale = "en"
	for key: String in catalog.keys.keys():
		translation.add_message(key, str(catalog.keys[key]))
	TranslationServer.add_translation(translation)
	TranslationServer.set_locale("en")
