class_name TribulationSim
extends RefCounted

## Deterministic 10 Hz tribulation. Commands in, ticks forward.

var state: TribulationState = TribulationState.new()
var _rng: SimRng
var _content: ContentDB
var _heart_nodes: Array = []


func _init(rng: SimRng, content: ContentDB) -> void:
	_rng = rng
	_content = content
	_heart_nodes = content.heart_nodes()


func start(realm_id: String, prep: Dictionary) -> void:
	state = TribulationState.new()
	state.realm_id = realm_id
	state.dao_heart = float(prep.get("dao_heart", 50.0))
	state.karma = float(prep.get("karma", 0.0))
	state.window = TribulationMath.guard_window(prep, _content)
	state.rescue = TribulationOdds.rescue(prep, _content)
	var record: Dictionary = _content.tribulation_realm(realm_id)
	state.acts = int(record.get("acts", 1))
	state.waves_total = int(record.get("waves", 3))
	_pick_tier(record)
	state.rng_state = _rng.get_state()
	_begin_wave()


func restore(data: Dictionary) -> void:
	state.from_dict(data)
	if state.rng_state != 0:
		_rng.set_state(state.rng_state)


func apply_command(kind: String, payload: Dictionary = {}) -> SimResult:
	if state.outcome != "ongoing":
		return SimResult.fail("error.unknown_command")
	var result: SimResult = SimResult.fail("error.unknown_command")
	match kind:
		"guard_lane":
			result = _guard_lane(int(payload.get("lane", -1)))
		"heart_choice":
			result = _heart_choice(str(payload.get("choice_id", "")))
		"absorb_hold":
			if state.act == 3:
				state.holding = true
				result = SimResult.success()
		"absorb_release":
			result = _absorb_release()
	return result


func tick() -> void:
	if state.outcome != "ongoing":
		return
	state.tick += 1
	state.near_miss = false
	if state.act == 1:
		_tick_thunder()
	elif state.act == 3:
		_tick_absorb()
	state.rng_state = _rng.get_state()


func absorb_beat() -> int:
	return _content.trib_int("absorb_beat_ticks", 24)


func current_heart() -> Dictionary:
	if state.heart_index < 0 or state.heart_index >= _heart_nodes.size():
		return {}
	var node: Variant = _heart_nodes[state.heart_index]
	if typeof(node) != TYPE_DICTIONARY:
		return {}
	return node


func _pick_tier(record: Dictionary) -> void:
	var tiers: Variant = record.get("tiers", [])
	if typeof(tiers) != TYPE_ARRAY or (tiers as Array).is_empty():
		return
	var rows: Array = tiers
	var weights: Array[float] = [5.0, 4.0, 4.0]
	var index: int = _rng.weighted_pick(weights)
	if index >= rows.size():
		index = 0
	var tier: Dictionary = rows[index]
	state.tier_id = str(tier.get("id", "steady"))
	var patterns: Variant = tier.get("patterns", [])
	state.patterns = patterns if typeof(patterns) == TYPE_ARRAY else []


func _begin_wave() -> void:
	state.act = 1
	state.phase = "telegraph"
	state.guard_left = [0, 0, 0]
	state.struck_lanes = []
	if state.wave_index >= state.patterns.size():
		_after_thunder()
		return
	var pattern: Dictionary = state.patterns[state.wave_index]
	state.telegraph_max = int(pattern.get("telegraph_ticks", 12))
	state.telegraph_left = state.telegraph_max
	var lanes: Variant = pattern.get("lanes", [])
	if typeof(lanes) == TYPE_ARRAY:
		for lane: Variant in lanes:
			state.struck_lanes.append(int(lane))


func _tick_thunder() -> void:
	if state.telegraph_left > 0:
		state.telegraph_left -= 1
	if state.telegraph_left <= 0:
		_resolve_wave()
		return
	for i: int in 3:
		if state.guard_left[i] > 0:
			state.guard_left[i] -= 1


func _resolve_wave() -> void:
	var missed: int = 0
	var closest: int = 99
	for lane: int in state.struck_lanes:
		if lane < 0 or lane > 2 or state.guard_left[lane] <= 0:
			missed += 1
		else:
			closest = mini(closest, state.guard_left[lane])
	state.last_wave_ok = missed == 0
	if missed == 0:
		state.waves_guarded += 1
		if closest <= 1:
			state.near_miss = true
	else:
		var drain: float = _content.trib_float("tribulation_miss_shield", 0.18)
		state.shield = maxf(state.shield - drain * float(missed), 0.0)
	state.wave_index += 1
	if state.wave_index >= state.waves_total:
		_after_thunder()
	else:
		_begin_wave()


func _after_thunder() -> void:
	if state.acts <= 1:
		_finish()
		return
	state.act = 2
	state.phase = "heart"
	state.heart_index = 0
	state.telegraph_left = 0


func _guard_lane(lane: int) -> SimResult:
	if state.act != 1 or lane < 0 or lane > 2:
		return SimResult.fail("error.unknown_command")
	state.guard_left[lane] = state.window
	return SimResult.success_data({"lane": lane, "window": state.window})


func _heart_choice(choice_id: String) -> SimResult:
	if state.act != 2:
		return SimResult.fail("error.unknown_command")
	var node: Dictionary = current_heart()
	var choice: Dictionary = _find_choice(node, choice_id)
	if choice.is_empty():
		return SimResult.fail("error.unknown_command")
	var bonus: float = TribulationMath.choice_bonus(choice, state.karma)
	var chance: float = TribulationMath.heart_chance(state.dao_heart, state.karma, bonus, _content)
	var ok: bool = _rng.randf() < chance
	var steadied: bool = not ok and state.rescue > 0.0 and _rng.randf() < state.rescue
	ok = ok or steadied
	state.last_heart_ok = ok
	if ok:
		state.heart_passed += 1
	else:
		state.act3_debuff += 1
	state.heart_index += 1
	if state.heart_index >= 3:
		_begin_absorb()
	return SimResult.success_data({"ok": ok, "chance": chance, "steadied": steadied})


func _find_choice(node: Dictionary, choice_id: String) -> Dictionary:
	var choices: Variant = node.get("choices", [])
	if typeof(choices) != TYPE_ARRAY:
		return {}
	for raw: Variant in choices:
		if typeof(raw) != TYPE_DICTIONARY:
			continue
		var choice: Dictionary = raw
		if str(choice.get("id", "")) == choice_id:
			return choice
	return {}


func _begin_absorb() -> void:
	state.act = 3
	state.phase = "absorb"
	state.absorb_tick = 0
	state.holding = false
	state.absorb_grade = ""


func _tick_absorb() -> void:
	state.absorb_tick += 1
	var beat: int = _content.trib_int("absorb_beat_ticks", 24)
	var good: int = maxi(_content.trib_int("absorb_good_ticks", 5) - state.act3_debuff, 1)
	if state.absorb_tick > beat + good:
		state.absorb_grade = "miss"
		_finish()


func _absorb_release() -> SimResult:
	if state.act != 3 or not state.holding:
		return SimResult.fail("error.unknown_command")
	var beat: int = _content.trib_int("absorb_beat_ticks", 24)
	var error_ticks: int = absi(state.absorb_tick - beat)
	state.absorb_grade = TribulationMath.absorb_grade(error_ticks, state.act3_debuff, _content)
	_finish()
	return SimResult.success_data({"grade": state.absorb_grade})


func _finish() -> void:
	state.phase = "done"
	state.score = TribulationMath.score_of(state, _content)
	state.outcome = TribulationMath.outcome_for(state.score, _content)
