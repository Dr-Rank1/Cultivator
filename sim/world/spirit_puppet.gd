class_name SpiritPuppet
extends RefCounted

## Nascent Soul helper that follows a set order while its owner is away.

const ORDERS: Array[String] = ["rest", "hunt", "gather", "treasure"]


static func unlocked(state: GameState, content: ContentDB) -> bool:
	return content.realm_order(state.realm_id) >= content.realm_order("nascent_soul")


static func order(state: GameState) -> Dictionary:
	var raw: Variant = state.journey.get("puppet", {})
	var row: Dictionary = raw if typeof(raw) == TYPE_DICTIONARY else {}
	return {
		"order": str(row.get("order", "rest")),
		"region": str(row.get("region", "frostpeak_ruins")),
		"reserve": float(row.get("reserve", 50.0)),
	}


static func reserves(content: ContentDB) -> Array:
	return content.world_tuning.get("puppet_reserve_years", [50])


static func configure(state: GameState, content: ContentDB, payload: Dictionary) -> SimResult:
	if not unlocked(state, content):
		return SimResult.fail("error.puppet_locked")
	var next: Dictionary = order(state)
	for key: String in ["order", "region", "reserve"]:
		if payload.has(key):
			next[key] = payload[key]
	var valid: bool = ORDERS.has(str(next["order"]))
	valid = valid and WorldMath.region_unlocked(state, content, str(next["region"]))
	if not valid:
		return SimResult.fail("error.unknown_command")
	next["reserve"] = maxf(float(next["reserve"]), 0.0)
	state.journey["puppet"] = next
	return SimResult.success_data(next)


static func tick(state: GameState, content: ContentDB, rng: SimRng, seconds: float) -> void:
	if not state.journey.has("puppet"):
		return
	var interval: float = content.world_float("puppet_interval_s", 30.0)
	var accum: float = float(state.journey.get("puppet_accum", 0.0)) + seconds
	while accum >= interval:
		accum -= interval
		_step(state, content, rng)
	state.journey["puppet_accum"] = accum


static func run_offline(state: GameState, content: ContentDB, rng: SimRng, seconds: float) -> void:
	if not state.journey.has("puppet") or seconds <= 0.0:
		return
	# A brief refocus keeps the report the player has not read yet.
	var interval: float = content.world_float("puppet_interval_s", 30.0)
	var steps: int = mini(
		int(seconds / interval), int(content.world_float("puppet_max_steps", 240.0))
	)
	var done: int = 0
	for _i: int in steps:
		if _step(state, content, rng):
			done += 1
	if done > 0:
		state.journey["puppet_report"] = int(state.journey.get("puppet_report", 0)) + done


static func _step(state: GameState, content: ContentDB, rng: SimRng) -> bool:
	var row: Dictionary = order(state)
	var kind: String = str(row["order"])
	if kind == "rest" or state.dead or not unlocked(state, content):
		return false
	var cost: float = WorldMath.years_cost(content, kind)
	if WorldMath.remaining_years(state) - cost < float(row["reserve"]):
		return false
	var nodes: Array[String] = []
	for raw: Variant in content.region(str(row["region"])).get("nodes", []):
		if str(WorldMath.node_record(content, str(raw)).get("kind", "")) == kind:
			nodes.append(str(raw))
	if nodes.is_empty():
		return false
	var node_id: String = nodes[rng.randi_range(0, nodes.size() - 1)]
	var node: Dictionary = WorldMath.node_record(content, node_id)
	var mult: float = content.world_float("puppet_loot_mult", 0.6)
	state.age_years += cost
	if kind == "gather":
		LootRoll.grant(state, "herbs", content.world_float("gather_herbs_max", 3.0) * mult)
		WorldDrops.after_node(state, content, rng, node_id, false)
		return true
	var table: Dictionary = content.loot_tables.get(str(node.get("loot_id", "")), {})
	var rolled: Dictionary = LootRoll.roll(table, rng)
	var item_id: String = str(rolled.get("item", ""))
	if item_id != "" and not content.artifacts.has(item_id):
		LootRoll.grant(state, item_id, float(rolled.get("amount", 0.0)) * mult)
	if kind == "hunt":
		var enemy_id: String = WorldDrops.next_enemy(state, content, node_id)
		state.bestiary[enemy_id] = true
		WorldDrops.after_fight(state, content, rng, node_id, enemy_id, false)
	else:
		WorldDrops.after_node(state, content, rng, node_id, true)
	return true


static func report(state: GameState) -> int:
	return int(state.journey.get("puppet_report", 0))


static func clear_report(state: GameState) -> void:
	state.journey.erase("puppet_report")


static func regions(state: GameState, content: ContentDB) -> Array[String]:
	var ids: Array[String] = []
	for region_id: String in content.region_order:
		if WorldMath.region_unlocked(state, content, region_id):
			ids.append(region_id)
	return ids
