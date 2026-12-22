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
	_cast_resonance(sim)


static func _manual(sim: CombatSim) -> void:
	var intent: Dictionary = sim.current_intent()
	var targeting: String = str(intent.get("targeting", "single"))
	var left: int = sim.state.telegraph_left
	if left > 0 and left <= 3:
		sim.apply_command("parry")
	elif targeting == "single" and left == 1 and sim.state.player.dodge_cd <= 0:
		sim.apply_command("dodge")
	if targeting == "area" and left > 0 and left <= 4:
		sim.apply_command("guard_on")
	elif left == 0 or targeting != "area":
		sim.apply_command("guard_off")
	_cast_resonance(sim)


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
