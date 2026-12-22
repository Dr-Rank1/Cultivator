class_name TribulationPolicy
extends RefCounted

## Naive and manual-optimal choices for one tribulation tick.


static func act(sim: TribulationSim, policy: String) -> void:
	if sim.state.outcome != "ongoing":
		return
	if policy == "manual_optimal":
		_manual(sim)
	else:
		_naive(sim)


static func _manual(sim: TribulationSim) -> void:
	if sim.state.act == 1:
		_guard_struck(sim, true)
	elif sim.state.act == 2:
		_heart(sim, true)
	elif sim.state.act == 3:
		_absorb(sim, true)


static func _naive(sim: TribulationSim) -> void:
	if sim.state.act == 1:
		_guard_struck(sim, false)
	elif sim.state.act == 2:
		_heart(sim, false)
	elif sim.state.act == 3:
		_absorb(sim, false)


static func _guard_struck(sim: TribulationSim, optimal: bool) -> void:
	if sim.state.telegraph_left <= 0:
		return
	if optimal:
		if sim.state.telegraph_left > sim.state.window:
			return
		for lane: int in sim.state.struck_lanes:
			if sim.state.guard_left[lane] <= 0:
				sim.apply_command("guard_lane", {"lane": lane})
		return
	if sim.state.telegraph_left == sim.state.telegraph_max:
		for lane: int in sim.state.struck_lanes:
			sim.apply_command("guard_lane", {"lane": lane})


static func _heart(sim: TribulationSim, optimal: bool) -> void:
	var node: Dictionary = sim.current_heart()
	var choices: Variant = node.get("choices", [])
	if typeof(choices) != TYPE_ARRAY or (choices as Array).is_empty():
		return
	var rows: Array = choices
	var pick: Dictionary = rows[0]
	if optimal:
		pick = _best_choice(rows, sim.state.karma)
	sim.apply_command("heart_choice", {"choice_id": str(pick.get("id", ""))})


static func _best_choice(rows: Array, karma: float) -> Dictionary:
	var best: Dictionary = rows[0]
	var best_bonus: float = -1.0
	for raw: Variant in rows:
		if typeof(raw) != TYPE_DICTIONARY:
			continue
		var choice: Dictionary = raw
		var bonus: float = TribulationMath.choice_bonus(choice, karma)
		if bonus > best_bonus:
			best_bonus = bonus
			best = choice
	return best


static func _absorb(sim: TribulationSim, optimal: bool) -> void:
	if not sim.state.holding:
		sim.apply_command("absorb_hold")
		if not optimal:
			sim.apply_command("absorb_release")
		return
	if optimal and sim.state.absorb_tick >= sim.absorb_beat():
		sim.apply_command("absorb_release")
