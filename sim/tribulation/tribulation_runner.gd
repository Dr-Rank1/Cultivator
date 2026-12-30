class_name TribulationRunner
extends RefCounted

## Runs seeded tribulations and summarises Ascend rate.


static func run_one(
	content: ContentDB, realm_id: String, policy: String, seed_value: int, loadout: Dictionary
) -> Dictionary:
	var rng: SimRng = SimRng.new(seed_value)
	var sim: TribulationSim = TribulationSim.new(rng, content)
	var prep: Dictionary = {
		"dao_heart": content.trib_float("dao_heart_start", 50.0),
		"karma": 0.0,
		"use_pill": bool(loadout.get("use_pill", false)),
		"use_talisman": bool(loadout.get("use_talisman", false)),
		"use_artifact": bool(loadout.get("use_artifact", false)),
		"timing_assist": bool(loadout.get("timing_assist", false)),
		"tribulation_insight": int(loadout.get("tribulation_insight", 0)),
	}
	sim.start(realm_id, prep)
	var guard: int = 0
	while sim.state.outcome == "ongoing" and guard < 800:
		TribulationPolicy.act(sim, policy)
		sim.tick()
		guard += 1
	return {
		"outcome": sim.state.outcome,
		"score": sim.state.score,
		"ascend": sim.state.outcome == "ascend",
		"ticks": sim.state.tick,
		"tier_id": sim.state.tier_id,
	}


static func run_many(
	content: ContentDB,
	realm_id: String,
	policy: String,
	runs: int,
	seed_value: int,
	loadout: Dictionary
) -> Dictionary:
	var ascends: int = 0
	var scores: Array[float] = []
	for i: int in runs:
		var row: Dictionary = run_one(content, realm_id, policy, seed_value + i, loadout)
		if bool(row.get("ascend", false)):
			ascends += 1
		scores.append(float(row.get("score", 0.0)))
	scores.sort()
	var median: float = 0.0
	if not scores.is_empty():
		median = scores[int(scores.size() / 2)]
	return {
		"runs": runs,
		"ascend_rate": float(ascends) / float(maxi(runs, 1)),
		"median_score": median,
	}
