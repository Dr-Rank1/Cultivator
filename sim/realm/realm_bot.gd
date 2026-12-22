class_name RealmBot
extends RefCounted

## Headless Secret Realm player used by tests and the balance tool.


static func run_one(content: ContentDB, tier: int, seed_value: int) -> Dictionary:
	var state: GameState = _core_life(content, seed_value)
	var rng: SimRng = SimRng.new(seed_value)
	var started: SimResult = RealmFlow.start(state, content, tier, seed_value)
	if not started.ok:
		return {"cleared": false, "seconds": 0.0, "floors": 0}
	var seconds: float = 0.0
	var guard: int = 0
	while RealmFlow.active(state) and str(state.realm_run.get("phase", "")) != "summary":
		guard += 1
		if guard > 40:
			break
		var phase: String = str(state.realm_run.get("phase", ""))
		if phase == "offer":
			_pick(state, content, rng)
			seconds += float(content.secret_tuning.get("choice_seconds", 10))
			continue
		var node: Dictionary = RealmNodes.current(state)
		var kind: String = str(node.get("kind", ""))
		if kind == "combat" or kind == "elite" or kind == "boss":
			RealmFlow.enter(state, content)
			var fight: Dictionary = _fight(state, content, seed_value + guard)
			seconds += float(fight.get("seconds", 0.0))
			seconds += float(content.secret_tuning.get("floor_seconds", 22))
			RealmFlow.on_fight_end(state, content, rng, bool(fight.get("win", false)))
			state.pending_fight = ""
		elif kind == "rest":
			RealmFlow.handle(state, content, rng, SimCommand.new("realm_rest"))
			seconds += float(content.secret_tuning.get("floor_seconds", 22))
		elif kind == "treasure":
			RealmFlow.handle(state, content, rng, SimCommand.new("realm_treasure"))
			seconds += float(content.secret_tuning.get("floor_seconds", 22))
		elif kind == "merchant":
			var buy: SimResult = RealmFlow.handle(state, content, rng, SimCommand.new("realm_buy"))
			if not buy.ok:
				RealmNodes.finish_floor(state, content, rng)
			seconds += float(content.secret_tuning.get("floor_seconds", 22))
		elif kind == "event":
			RealmFlow.handle(
				state, content, rng, SimCommand.new("realm_event", {"choice": "insight"})
			)
			seconds += float(content.secret_tuning.get("floor_seconds", 22))
		else:
			break
	var cleared: bool = bool(state.realm_run.get("cleared", false))
	var floors: int = int(state.realm_run.get("index", 0))
	return {"cleared": cleared, "seconds": seconds, "floors": floors, "seed": seed_value}


static func run_many(content: ContentDB, tier: int, runs: int, seed_value: int) -> Dictionary:
	var wins: int = 0
	var seconds: Array[float] = []
	for i: int in runs:
		var row: Dictionary = run_one(content, tier, seed_value + i)
		if bool(row.get("cleared", false)):
			wins += 1
		seconds.append(float(row.get("seconds", 0.0)))
	seconds.sort()
	var median: float = 0.0
	if not seconds.is_empty():
		median = seconds[seconds.size() / 2]
	return {
		"runs": runs,
		"tier": tier,
		"win_rate": float(wins) / float(maxi(runs, 1)),
		"median_seconds": median,
	}


static func _core_life(content: ContentDB, seed_value: int) -> GameState:
	var sim: GameSim = GameSim.new(SimRng.new(seed_value), ManualClock.new(), content)
	sim.prepare_new_life()
	sim.state.root_tier = "mixed"
	sim.apply_command(SimCommand.new("set_name", {"name": "Lin"}))
	sim.apply_command(SimCommand.new("choose_origin", {"origin_id": "orphan"}))
	sim.apply_command(SimCommand.new("begin_life"))
	sim.state.realm_id = "core_formation"
	sim.state.stage_index = 0
	sim.state.realm_tier_cleared = 2
	return sim.state


static func _pick(state: GameState, content: ContentDB, rng: SimRng) -> void:
	var offers: Variant = state.realm_run.get("offers", [])
	if typeof(offers) != TYPE_ARRAY or (offers as Array).is_empty():
		return
	var best: String = str((offers as Array)[0])
	var best_score: float = -1.0
	for item: Variant in offers:
		var relic_id: String = str(item)
		var row: Dictionary = content.relics.get(relic_id, {})
		var score: float = float(row.get("atk_mult", 1.0)) + float(row.get("hp_mult", 1.0)) * 0.4
		if str(row.get("element", "")) == state.root_primary:
			score += 0.05
		if score > best_score:
			best_score = score
			best = relic_id
	RealmFlow.pick(state, content, rng, best)
	RealmFlow.settle(state, content)


static func _fight(state: GameState, content: ContentDB, seed_value: int) -> Dictionary:
	var combat: CombatSim = CombatSim.new(SimRng.new(seed_value), content)
	var loadout: Array[String] = ["basic_strike", "cinder_palm", "stone_fist", "iron_needle"]
	combat.start(state.pending_fight, loadout, state.realm_id)
	ItemMods.apply_combat(combat, state, content)
	RealmCombat.apply(combat, state, content)
	var guard: int = 0
	while combat.state.outcome == "ongoing" and guard < 4000:
		CombatPolicy.act(combat, "auto")
		combat.tick()
		guard += 1
	var ratio: float = 0.0
	if combat.state.player.max_hp > 0.0:
		ratio = combat.state.player.hp / combat.state.player.max_hp
	state.realm_run["hp_ratio"] = clampf(ratio, 0.0, 1.0)
	return {
		"win": combat.state.outcome == "victory",
		"seconds": float(combat.state.tick) / 10.0,
	}
