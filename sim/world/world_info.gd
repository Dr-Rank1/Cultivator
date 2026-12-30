class_name WorldInfo
extends RefCounted

## Read-only queries for the map, cave, and sect screens.


static func nodes(content: ContentDB, region_id: String) -> Array[String]:
	var out: Array[String] = []
	for raw: Variant in content.region(region_id).get("nodes", []):
		out.append(str(raw))
	return out


static func region_of(content: ContentDB, id: String) -> String:
	if content.regions.has(id):
		return id
	return str(WorldMath.node_record(content, id).get("region_id", ""))


static func newest(state: GameState, content: ContentDB) -> String:
	var best: String = content.region_order[0]
	for id: String in content.region_order:
		if WorldMath.region_unlocked(state, content, id):
			best = id
	return best


static func progress(state: GameState, region_id: String) -> int:
	return int(state.region_progress.get(region_id, 0))


## Share of the route lit so far. One trip per node lights the whole route.
static func lit(state: GameState, content: ContentDB, region_id: String) -> float:
	if not WorldMath.region_unlocked(state, content, region_id):
		return 0.0
	var total: float = maxf(nodes(content, region_id).size(), 1.0)
	return clampf((progress(state, region_id) + 1) / total, 0.0, 1.0)


## The open node to suggest: the goal's node, then the first unvisited, then any open one.
static func suggest(state: GameState, content: ContentDB, region_id: String) -> String:
	var ids: Array[String] = nodes(content, region_id)
	var goal: String = str(NextGoal.pick(state, content).get("id", ""))
	if ids.has(goal) and WorldMath.block_key(state, content, goal) == "":
		return goal
	var start: int = progress(state, region_id) % maxi(ids.size(), 1)
	for i: int in ids.size():
		var id: String = ids[(start + i) % ids.size()]
		var kind: String = str(content.nodes[id].get("kind", ""))
		if kind != "boss" and WorldMath.block_key(state, content, id) == "":
			return id
	return ""


static func rest_left(state: GameState, node_id: String) -> float:
	return maxf(float(state.node_ready_at.get(node_id, 0.0)) - state.game_seconds, 0.0)


static func rest_ratio(state: GameState, content: ContentDB, node_id: String) -> float:
	var kind: String = str(WorldMath.node_record(content, node_id).get("kind", ""))
	return rest_left(state, node_id) / maxf(WorldMath.cooldown_s(content, kind), 0.01)


## Everything a node may drop, including its loot table.
static func finds(state: GameState, content: ContentDB, node_id: String) -> Array[String]:
	var out: Array[String] = []
	out.assign(WorldDrops.preview(state, content, node_id)["items"])
	var node: Dictionary = WorldMath.node_record(content, node_id)
	var table: Dictionary = content.loot_tables.get(str(node.get("loot_id", "")), {})
	for roll: Dictionary in table.get("rolls", []):
		var id: String = str(roll.get("item", ""))
		if id != "" and not out.has(id):
			out.append(id)
	return out


static func unlock_realm(content: ContentDB, region_id: String) -> String:
	return str(content.region(region_id).get("unlock_realm", "body_tempering"))


## Foes of one realm, weakest first and bosses last.
static func sparring(content: ContentDB, realm_id: String) -> Array[String]:
	var out: Array[String] = []
	for id: String in content.enemies:
		if str(content.enemies[id].get("realm_id", "")) == realm_id:
			out.append(id)
	out.sort_custom(
		func(a: String, b: String) -> bool:
			var x: Dictionary = content.enemies[a]
			var y: Dictionary = content.enemies[b]
			if bool(x.get("boss", false)) != bool(y.get("boss", false)):
				return bool(y.get("boss", false))
			return float(x.get("hp", 0)) < float(y.get("hp", 0))
	)
	return out
