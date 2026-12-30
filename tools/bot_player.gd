class_name BotPlayer
extends RefCounted

## Seeded policy bot. Plays from new life toward Nascent Soul with public commands.

const STEP_S: float = 20.0
const SOFT_LOCK_S: float = 600.0
const MAX_LIFE_S: float = 120.0 * 3600.0

const ACTIONS: GDScript = preload("res://tools/bot_actions.gd")
const EVENTS: GDScript = preload("res://tools/bot_events.gd")

var content: ContentDB
var style: String = "casual"
var seed_value: int = 1
var sim: GameSim
var clock: ManualClock
var elapsed_s: float = 0.0
var last_progress_s: float = 0.0
var soft_lock: bool = false
var times: Dictionary = {}
var stones_start: float = 0.0
var hunts: int = 0
var wins: int = 0
var trib_tries: int = 0
var trib_ascends: int = 0
var stop_realm: String = "nascent_soul"
var timing_assist: bool = false


func _init(db: ContentDB, playstyle: String, seed_in: int) -> void:
	content = db
	style = playstyle
	seed_value = seed_in
	clock = ManualClock.new()
	sim = GameSim.new(SimRng.new(seed_in), clock, content)


func play() -> Dictionary:
	_start_life()
	stones_start = sim.state.stones
	while elapsed_s < MAX_LIFE_S and sim.state.realm_id != stop_realm:
		if sim.state.dead:
			ACTIONS.recover_death(sim, content)
			_mark_progress()
		var qi_before: float = sim.state.qi
		if _act():
			_mark_progress()
		_advance()
		if sim.state.qi > qi_before + 0.01:
			_mark_progress()
		_note_realms()
		if elapsed_s - last_progress_s >= SOFT_LOCK_S:
			soft_lock = true
			break
	_note_realms()
	var hours: float = maxf(elapsed_s / 3600.0, 0.001)
	return {
		"style": style,
		"seed": seed_value,
		"soft_lock": soft_lock,
		"elapsed_s": elapsed_s,
		"realm_id": sim.state.realm_id,
		"stage_index": sim.state.stage_index,
		"times": times.duplicate(),
		"dead": sim.state.dead,
		"lifespan_left": sim.state.lifespan_years - sim.state.age_years,
		"insight": sim.state.insight,
		"stones_per_hour": (sim.state.stones - stones_start) / hours,
		"hunt_win_rate": float(wins) / float(maxi(hunts, 1)),
		"root_tier": sim.state.root_tier,
		"qi_rate": sim.qi_per_second(),
		"trib_tries": trib_tries,
		"trib_ascends": trib_ascends,
		"qi": sim.state.qi,
		"pills": sim.state.foundation_pills,
		"herbs": ItemBag.count(sim.state, "herbs"),
		"cloudmoss": ItemBag.count(sim.state, "cloudmoss"),
		"beast_core": ItemBag.count(sim.state, "beast_core"),
		"pending_node": sim.state.pending_node,
		"pending_fight": sim.state.pending_fight,
		"furnace": sim.state.furnace_recipe,
		"alchemy": AlchemyMath.unlocked(sim.state, content),
		"gate_block": sim.breakthrough_block_key(),
		"age": sim.state.age_years,
		"lifespan": sim.state.lifespan_years,
		"nascent_pills": sim.state.nascent_pills,
		"rime_core": ItemBag.count(sim.state, "rime_core"),
		"jade_core": ItemBag.count(sim.state, "jade_core"),
		"core_pills": sim.state.core_pills,
		"realm_phase": str(sim.state.realm_run.get("phase", "")),
		"injured": sim.state.injured,
		"rank": Rankings.rank(sim.state, content),
	}


func _start_life() -> void:
	sim.prepare_new_life()
	var guard: int = 0
	while sim.state.root_tier != "mixed" and sim.state.rerolls_left > 0 and guard < 3:
		sim.apply_command(SimCommand.new("reroll_root"))
		guard += 1
	ACTIONS.force_mixed(sim)
	sim.apply_command(SimCommand.new("set_name", {"name": "Bot"}))
	sim.apply_command(SimCommand.new("choose_origin", {"origin_id": "orphan"}))
	sim.apply_command(SimCommand.new("begin_life"))
	sim.apply_command(SimCommand.new("tutorial_skip"))
	sim.apply_command(SimCommand.new("set_wander", {"enabled": true}))
	times["start"] = 0.0
	last_progress_s = 0.0


func _act() -> bool:
	var acted: bool = false
	if sim.state.pending_fight != "":
		acted = _resolve_fight()
	elif sim.at_major_gate():
		if RealmFlow.active(sim.state):
			sim.apply_command(SimCommand.new("realm_abandon"))
		acted = _gate()
	elif sim.breakthrough_block_key() == "":
		acted = sim.apply_command(SimCommand.new("breakthrough")).ok
	else:
		acted = _idle_actions()
	return acted


func _idle_actions() -> bool:
	_cultivate()
	var acted: bool = false
	if ACTIONS.tend_lifespan(sim, content):
		acted = true
	elif ACTIONS.heal_injury(sim, content):
		acted = true
	elif ACTIONS.use_qi_pill(sim):
		acted = true
	elif ACTIONS.brew_needed(sim, content):
		acted = true
	elif _need_mats() and _gather_or_hunt():
		acted = true
	elif style != "impatient" and _try_event():
		acted = true
	elif _need_cores() and _hunt():
		acted = true
	elif ACTIONS.cave_up(sim, content):
		acted = true
	elif ACTIONS.sect_up(sim, content):
		if sim.state.pending_fight != "":
			_resolve_fight()
		acted = true
	else:
		ACTIONS.equip_any(sim)
	return acted


func _gather_or_hunt() -> bool:
	if _need_cores() and _hunt():
		return true
	if ACTIONS.explore_kind(sim, content, "gather").ok:
		return true
	return _hunt()


func _try_event() -> bool:
	var event_result: SimResult = ACTIONS.explore_kind(sim, content, "event")
	if not event_result.ok:
		return false
	_finish_event(event_result)
	return true


func _gate() -> bool:
	var block: String = sim.breakthrough_block_key()
	var acted: bool = false
	if block == "ui.tribulation_need_pill":
		acted = _seek_gate_pill()
	elif block == "ui.break_need_qi":
		ACTIONS.heal_injury(sim, content)
		_cultivate()
		acted = true
	elif block == "":
		acted = _attempt_tribulation()
	return acted


func _seek_gate_pill() -> bool:
	if ACTIONS.brew_needed(sim, content):
		return true
	if _hunt():
		return true
	if ACTIONS.explore_kind(sim, content, "gather").ok:
		return true
	return _try_event()


func _attempt_tribulation() -> bool:
	trib_tries += 1
	var outcome: String = ACTIONS.tribulate(
		sim, content, "manual_optimal", seed_value + int(elapsed_s), true, timing_assist
	)
	if outcome == "ascend":
		trib_ascends += 1
	return outcome != "" and not outcome.begins_with("ui.")


func _cultivate() -> void:
	var taps: int = 2 if style in ["efficient", "casual", "impatient"] else 1
	for _i: int in taps:
		sim.apply_command(SimCommand.new("breath_tap"))
	if style == "efficient" and int(elapsed_s) % 600 == 0 and sim.seclusion_block_key() == "":
		sim.apply_command(SimCommand.new("start_seclusion", {"seconds": 120.0}))


func _need_cores() -> bool:
	match sim.state.realm_id:
		"qi_condensation":
			return sim.state.foundation_pills <= 0 and ACTIONS.count(sim, "beast_core") < 1.0
		"foundation":
			return sim.state.core_pills <= 0 and ACTIONS.count(sim, "jade_core") < 1.0
		"core_formation":
			return sim.state.nascent_pills <= 0 and ACTIONS.count(sim, "rime_core") < 1.0
		_:
			return false


func _need_mats() -> bool:
	match sim.state.realm_id:
		"body_tempering":
			return ACTIONS.count(sim, "herbs") < 4.0
		"qi_condensation":
			return (
				sim.state.foundation_pills <= 0
				and (
					ACTIONS.count(sim, "herbs") < 6.0
					or ACTIONS.count(sim, "cloudmoss") < 2.0
					or ACTIONS.count(sim, "beast_core") < 1.0
				)
			)
		"foundation":
			return sim.state.core_pills <= 0 and ACTIONS.count(sim, "jade_core") < 1.0
		"core_formation":
			return sim.state.nascent_pills <= 0 and ACTIONS.count(sim, "rime_core") < 1.0
		_:
			return false


func _hunt() -> bool:
	var result: SimResult = ACTIONS.explore_kind(sim, content, "hunt")
	if not result.ok:
		return false
	return _resolve_fight()


func _resolve_fight() -> bool:
	hunts += 1
	var policy: String = "auto" if style != "efficient" else "manual_optimal"
	var win: bool = ACTIONS.fight(sim, content, policy, seed_value + hunts, timing_assist)
	if win:
		wins += 1
	return true


func _finish_event(result: SimResult) -> void:
	var event_id: String = str(result.data.get("event_id", ""))
	var path: String = str(result.data.get("file", ""))
	if event_id == "":
		sim.apply_command(SimCommand.new("finish_event", {"event_id": ""}))
		return
	EVENTS.resolve(sim, content, event_id, path)
	if sim.state.pending_fight != "":
		_resolve_fight()
		sim.apply_command(SimCommand.new("finish_event", {"event_id": event_id}))


func _advance() -> void:
	clock.advance(STEP_S)
	if sim.state.seclusion_remaining > 0.0:
		sim.advance_mode(STEP_S, "seclusion")
	else:
		sim.advance(STEP_S)
	elapsed_s += STEP_S


func _note_realms() -> void:
	if sim.state.stage_index >= 1 and not times.has("first_minor"):
		times["first_minor"] = elapsed_s
	if not times.has(sim.state.realm_id) or fmod(elapsed_s, 300.0) < STEP_S:
		sim.apply_command(SimCommand.new("claim_all"))
	if not times.has(sim.state.realm_id):
		times[sim.state.realm_id] = elapsed_s


func _mark_progress() -> void:
	last_progress_s = elapsed_s
