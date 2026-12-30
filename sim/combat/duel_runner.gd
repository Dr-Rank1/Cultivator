class_name DuelRunner
extends RefCounted

## Runs seeded duels and summarises win rate, duration, damage, and resonance.


## The techniques every cultivator of the enemy's realm carries.
static func realm_loadout(content: ContentDB, enemy_id: String) -> Array[String]:
	var state: GameState = GameState.new()
	state.realm_id = _realm(content, enemy_id)
	Loadout.grant_realm(state, content)
	return Loadout.active(state, content)


static func _realm(content: ContentDB, enemy_id: String) -> String:
	var enemy: Dictionary = content.enemies.get(enemy_id, {})
	return str(enemy.get("realm_id", "body_tempering"))


## The player fights at the enemy's realm. `prepared` stands in for pills and gear.
static func run_one(
	content: ContentDB,
	enemy_id: String,
	loadout: Array[String],
	policy: String,
	seed_value: int,
	prepared: bool = false
) -> Dictionary:
	var rng: SimRng = SimRng.new(seed_value)
	var sim: CombatSim = CombatSim.new(rng, content)
	sim.start(enemy_id, loadout, _realm(content, enemy_id))
	if prepared:
		var lift: float = content.combat_float("prepared_stat_mult", 1.3)
		sim.state.player.max_hp *= lift
		sim.state.player.hp = sim.state.player.max_hp
		sim.state.player.atk *= lift
	var guard: int = 0
	while sim.state.outcome == "ongoing" and guard < 4000:
		CombatPolicy.act(sim, policy)
		sim.tick()
		guard += 1
	var ticks: int = maxi(sim.state.tick, 1)
	return {
		"outcome": sim.state.outcome,
		"win": sim.state.outcome == "victory",
		"ticks": sim.state.tick,
		"damage_taken": sim.state.damage_taken,
		"resonance_uptime": float(sim.state.resonance_ticks) / float(ticks),
		"loot_item": sim.state.loot_item,
		"loot_amount": sim.state.loot_amount,
	}


static func run_many(
	content: ContentDB,
	enemy_id: String,
	loadout: Array[String],
	policy: String,
	runs: int,
	seed_value: int,
	prepared: bool = false
) -> Dictionary:
	var wins: int = 0
	var durations: Array[float] = []
	var damages: Array[float] = []
	var uptimes: Array[float] = []
	for i: int in runs:
		var row: Dictionary = run_one(content, enemy_id, loadout, policy, seed_value + i, prepared)
		if bool(row.get("win", false)):
			wins += 1
		durations.append(float(row.get("ticks", 0)))
		damages.append(float(row.get("damage_taken", 0.0)))
		uptimes.append(float(row.get("resonance_uptime", 0.0)))
	return {
		"runs": runs,
		"win_rate": float(wins) / float(maxi(runs, 1)),
		"median_duration": _median(durations),
		"median_damage": _median(damages),
		"resonance_uptime": _median(uptimes),
	}


static func _median(values: Array[float]) -> float:
	if values.is_empty():
		return 0.0
	var copy: Array[float] = values.duplicate()
	copy.sort()
	var mid: int = copy.size() / 2
	if copy.size() % 2 == 1:
		return copy[mid]
	return (copy[mid - 1] + copy[mid]) * 0.5
