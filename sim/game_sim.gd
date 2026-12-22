class_name GameSim
extends RefCounted

## Pure simulation facade. Inject Rng, Clock, and ContentDB.

const OFFLINE_CHUNK_SECONDS: float = 30.0
const OFFLINE_CHUNK_AFTER: float = 600.0

var state: GameState = GameState.new()
var events: EventLog = EventLog.new()
var pipeline: TickPipeline = TickPipeline.new()
var last_breath_grade: String = ""

var _rng: SimRng
var _clock: SimClock
var _content: ContentDB
var _offline_cap_seconds: float = 28800.0


func _init(rng: SimRng, clock: SimClock, content: ContentDB) -> void:
	_rng = rng
	_clock = clock
	_content = content
	_offline_cap_seconds = content.tuning_float("offline_cap_seconds", 28800.0)
	state.seed = rng.seed_value()
	state.rng_state = rng.get_state()
	state.last_unix = clock.unix_seconds()
	state.rerolls_left = int(content.tuning_float("root_free_rerolls", 3.0))
	state.lifespan_years = content.tuning_float("lifespan_start_years", 80.0)


func prepare_new_life() -> void:
	if state.root_tier != "":
		return
	LifeFlow.roll_root(state, _rng, _content)


func apply_command(command: SimCommand) -> SimResult:
	var result: SimResult = SimResult.fail("error.unknown_command")
	match command.kind:
		"noop":
			result = SimResult.success()
		"reroll_root":
			result = LifeFlow.reroll(state, _rng, _content)
		"set_name":
			result = LifeFlow.assign_name(state, _content, str(command.payload.get("name", "")))
		"choose_origin":
			result = LifeFlow.choose_origin(
				state, _content, str(command.payload.get("origin_id", ""))
			)
		"begin_life":
			result = LifeFlow.begin(state, _rng, _content, _clock, events)
		"breath_tap":
			result = _breath_tap()
		"breakthrough":
			result = _breakthrough()
		"start_seclusion":
			result = _start_seclusion(float(command.payload.get("seconds", 0.0)))
		"karmic_return":
			result = _karmic_return()
		"explore_node":
			result = WorldFlow.explore(
				state, _content, _rng, str(command.payload.get("node_id", ""))
			)
		"set_wander":
			result = WorldFlow.set_wander(state, bool(command.payload.get("enabled", false)))
		"finish_event":
			WorldFlow.finish_event(state, _content, str(command.payload.get("event_id", "")))
			result = SimResult.success()
		"finish_fight":
			result = _finish_fight(bool(command.payload.get("victory", false)))
		_:
			if ItemFlow.owns(command.kind):
				result = ItemFlow.handle(state, _content, _rng, command)
			elif CaveFlow.owns(command.kind):
				result = CaveFlow.handle(state, _content, command)
			elif SectFlow.owns(command.kind):
				result = SectFlow.handle(state, _content, _rng, command)
			elif RealmFlow.owns(command.kind):
				result = RealmFlow.handle(state, _content, _rng, command)
	return result


func process_frame(frame_dt: float) -> void:
	var ticks: int = pipeline.consume(frame_dt)
	for _i: int in ticks:
		_tick_once(pipeline.tick_dt())


func advance(seconds: float) -> void:
	if seconds <= 0.0:
		return
	if seconds > OFFLINE_CHUNK_AFTER:
		var remaining: float = seconds
		while remaining > 0.0:
			var chunk: float = minf(OFFLINE_CHUNK_SECONDS, remaining)
			_apply_seconds(chunk, "online")
			remaining -= chunk
		return
	_apply_seconds(seconds, "online")


func apply_offline() -> float:
	var now: float = _clock.unix_seconds()
	var elapsed: float = now - state.last_unix
	if elapsed < 0.0:
		elapsed = 0.0
	if elapsed > _offline_cap_seconds:
		elapsed = _offline_cap_seconds
	if elapsed <= 0.0:
		state.last_unix = now
		return 0.0
	var seclusion_time: float = minf(elapsed, state.seclusion_remaining)
	var rest: float = elapsed - seclusion_time
	if seclusion_time > 0.0:
		advance_mode(seclusion_time, "seclusion")
	if rest > 0.0:
		advance_mode(rest, "offline")
		WorldFlow.apply_offline_wander(state, _content, _rng, rest)
	state.last_unix = now
	if elapsed > 0.0:
		events.push(SimEvent.new("offline_applied", {"seconds": elapsed}))
	return elapsed


func advance_mode(seconds: float, mode: String) -> void:
	if seconds <= 0.0:
		return
	if seconds > OFFLINE_CHUNK_AFTER:
		var remaining: float = seconds
		while remaining > 0.0:
			var chunk: float = minf(OFFLINE_CHUNK_SECONDS, remaining)
			_apply_seconds(chunk, mode)
			remaining -= chunk
		return
	_apply_seconds(seconds, mode)


func snapshot() -> GameState:
	state.rng_state = _rng.get_state()
	return state


func load_state(loaded: GameState) -> void:
	state = loaded
	_rng = SimRng.new(state.seed)
	if state.rng_state != 0:
		_rng.set_state(state.rng_state)


func qi_per_second() -> float:
	if not state.life_started or state.dead:
		return 0.0
	var rate: float = CultivationMath.qi_per_second(state, _content)
	if state.seclusion_remaining > 0.0:
		rate *= _content.tuning_float("seclusion_qi_mult", 1.35)
	return rate


func breakthrough_block_key() -> String:
	return CultivationMath.breakthrough_block_key(state, _content)


func at_major_gate() -> bool:
	return CultivationMath.at_major_gate(state, _content)


func seclusion_block_key() -> String:
	return CultivationMath.seclusion_block_key(state, _content)


func stage_cost() -> float:
	return CultivationMath.stage_cost(state, _content)


func _tick_once(dt: float) -> void:
	state.tick += 1
	_apply_seconds(dt, "online")
	events.push(SimEvent.new("tick", {"tick": state.tick, "qi": state.qi}))


func _apply_seconds(seconds: float, mode: String) -> void:
	if seconds <= 0.0:
		return
	if not state.life_started or state.dead:
		state.last_unix = _clock.unix_seconds()
		return
	state.game_seconds += seconds
	var rate: float = CultivationMath.qi_per_second(state, _content)
	var age_mode: String = "idle"
	if state.seclusion_remaining > 0.0 or mode == "seclusion":
		rate *= _content.tuning_float("seclusion_qi_mult", 1.35)
		age_mode = "seclusion"
	elif mode == "offline":
		rate *= _content.tuning_float("offline_efficiency", 0.42)
	state.qi += rate * seconds
	var months: float = CultivationMath.age_months_per_second(state, _content, age_mode) * seconds
	state.age_years += months / 12.0
	var period: float = _content.tuning_float("breath_period_s", 2.4)
	if period > 0.0:
		state.breath_phase = fmod(state.breath_phase + seconds / period, 1.0)
	if state.seclusion_remaining > 0.0:
		state.seclusion_remaining = maxf(state.seclusion_remaining - seconds, 0.0)
		if state.seclusion_remaining <= 0.0:
			events.push(SimEvent.new("seclusion_complete", {}))
	if state.age_years >= state.lifespan_years:
		state.dead = true
		state.seclusion_remaining = 0.0
		events.push(SimEvent.new("natural_death", {"age_years": state.age_years}))
	if mode == "online":
		WorldFlow.tick_wander(state, _content, _rng, seconds)
	AlchemyFlow.tick(state, _content, seconds)
	CaveFlow.tick(state, _content, seconds)
	SectFlow.tick(state, _content, seconds)
	state.last_unix = _clock.unix_seconds()


func _finish_fight(victory: bool) -> SimResult:
	var mission_id: String = state.sect_mission
	var rival: bool = state.pending_rival
	var realm_fight: bool = RealmFlow.in_fight(state)
	var result: SimResult = WorldFlow.finish_fight(state, _content, _rng, victory)
	SectFlow.on_fight_end(state, _content, victory, mission_id, rival)
	if realm_fight:
		RealmFlow.on_fight_end(state, _content, _rng, victory)
	return result


func _breath_tap() -> SimResult:
	if not state.life_started or state.dead:
		return SimResult.fail("ui.break_no_life")
	var grade: String = CultivationMath.breath_grade(state.breath_phase, _content)
	var bonus: float = CultivationMath.breath_bonus(grade, state.breath_combo, _content)
	if grade == "miss":
		state.breath_combo = 0
	else:
		var cap: int = int(_content.tuning_float("breath_combo_cap", 10.0))
		state.breath_combo = mini(state.breath_combo + 1, cap)
	state.qi += bonus
	last_breath_grade = grade
	events.push(SimEvent.new("breath_tap", {"grade": grade, "qi": bonus}))
	return SimResult.success_data({"grade": grade, "qi": bonus, "combo": state.breath_combo})


func _breakthrough() -> SimResult:
	var block: String = breakthrough_block_key()
	if block != "":
		return SimResult.fail(block)
	if CultivationMath.at_major_gate(state, _content):
		return SimResult.fail("ui.tribulation_prep")
	var cost: float = stage_cost()
	state.qi -= cost
	state.stage_index += 1
	events.push(SimEvent.new("breakthrough", {"stage": state.stage_index}))
	return SimResult.success_data({"stage": state.stage_index})


func _start_seclusion(seconds: float) -> SimResult:
	var block: String = seclusion_block_key()
	if block != "":
		return SimResult.fail(block)
	if seconds <= 0.0:
		return SimResult.fail("error.seclusion_duration")
	var cap: float = CultivationMath.seclusion_cap_seconds(state, _content)
	state.seclusion_remaining = minf(seconds, cap)
	events.push(SimEvent.new("seclusion_started", {"seconds": state.seclusion_remaining}))
	return SimResult.success_data({"seconds": state.seclusion_remaining})


func _karmic_return() -> SimResult:
	if not state.dead:
		return SimResult.fail("error.not_dead")
	state = LifeFlow.karmic_return(state, _rng, _content, _clock, events)
	return SimResult.success()
