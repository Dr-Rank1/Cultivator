class_name CombatPolicy
extends RefCounted

## Naive, auto, and manual-optimal command choices for one tick.


static func act(sim: CombatSim, policy: String) -> void:
	if sim.state.outcome != "ongoing":
		return
	match policy:
		"manual_optimal":
			_manual(sim)
		"auto":
			_auto(sim)
		_:
			_naive(sim)


static func _naive(sim: CombatSim) -> void:
	_cast_first_ready(sim)


static func _auto(sim: CombatSim) -> void:
	var guard_window: int = sim.content().combat_int("auto_guard_telegraph_ticks", 4)
	if sim.state.telegraph_left > 0 and sim.state.telegraph_left <= guard_window:
		sim.apply_command("guard_on")
	else:
		sim.apply_command("guard_off")
	if sim.state.player.guarding and sim.state.player.qi < 8.0:
		return
	_cast(sim)


static func _cast(sim: CombatSim) -> void:
	if _large(sim):
		_hold_chain(sim)
	else:
		_cast_resonance(sim)


static func _large(sim: CombatSim) -> bool:
	return sim.state.player.loadout.size() >= sim.content().combat_int("auto_chain_min_loadout", 5)


## Large loadouts drain qi fast, so wait briefly for the next link of the chain.
static func _hold_chain(sim: CombatSim) -> void:
	var player: CombatActor = sim.state.player
	var want: String = str(CombatMath.GENERATES.get(player.last_element, ""))
	var patience: int = sim.content().combat_int("auto_chain_wait_ticks", 20)
	var best: String = ""
	var best_power: float = -1.0
	var hold: bool = false
	for technique_id: String in player.loadout:
		var tech: Dictionary = sim.content().techniques.get(technique_id, {})
		if want == "" or str(tech.get("element", "")) != want:
			continue
		if _ready(sim, technique_id):
			var power: float = float(tech.get("power", 0.0))
			if power > best_power:
				best = technique_id
				best_power = power
		elif int(player.cooldowns.get(technique_id, 0)) <= patience:
			hold = true
	if best != "":
		sim.apply_command("cast", {"technique_id": best})
	elif not hold:
		_cast_first_ready(sim)


static func _manual(sim: CombatSim) -> void:
	var intent: Dictionary = sim.current_intent()
	var targeting: String = str(intent.get("targeting", "single"))
	var left: int = sim.state.telegraph_left
	if left > 0 and left <= 3:
		sim.apply_command("parry")
	elif targeting == "single" and left == 1 and sim.state.player.dodge_cd <= 0:
		sim.apply_command("dodge")
	if _large(sim):
		_guard_basic(sim, left)
	elif targeting == "area" and left > 0 and left <= 4:
		sim.apply_command("guard_on")
	elif left == 0 or targeting != "area":
		sim.apply_command("guard_off")
	_cast(sim)


## Parries cover telegraphed moves, so Guard only meets a basic attack late in a wind-up.
static func _guard_basic(sim: CombatSim, left: int) -> void:
	var enemy: CombatActor = sim.state.enemy
	var window: int = sim.content().combat_int("auto_guard_telegraph_ticks", 4)
	if left > 0 and left <= window and enemy.basic_cd <= 1 and not enemy.staggered:
		sim.apply_command("guard_on")
	else:
		sim.apply_command("guard_off")


static func _cast_first_ready(sim: CombatSim) -> void:
	for technique_id: String in sim.state.player.loadout:
		if _ready(sim, technique_id):
			sim.apply_command("cast", {"technique_id": technique_id})
			return


static func _cast_resonance(sim: CombatSim) -> void:
	var want: String = str(CombatMath.GENERATES.get(sim.state.player.last_element, ""))
	if want != "":
		for technique_id: String in sim.state.player.loadout:
			var tech: Dictionary = sim.content().techniques.get(technique_id, {})
			if str(tech.get("element", "")) == want and _ready(sim, technique_id):
				sim.apply_command("cast", {"technique_id": technique_id})
				return
	_cast_first_ready(sim)


static func _ready(sim: CombatSim, technique_id: String) -> bool:
	var tech: Dictionary = sim.content().techniques.get(technique_id, {})
	if tech.is_empty():
		return false
	if int(sim.state.player.cooldowns.get(technique_id, 0)) > 0:
		return false
	return sim.state.player.qi >= float(tech.get("qi_cost", 0.0))
