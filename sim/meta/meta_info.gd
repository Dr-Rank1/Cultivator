class_name MetaInfo
extends RefCounted

## Read-only queries for the Dao, codex, and rankings screens.


static func star_stat(content: ContentDB, id: String) -> String:
	var effects: Array = (content.dao_nodes.get(id, {}) as Dictionary).get("effects", [])
	return str(effects[0].get("stat", "")) if not effects.is_empty() else ""


static func star_cost(content: ContentDB, id: String) -> float:
	return float((content.dao_nodes.get(id, {}) as Dictionary).get("cost", 0))


## The cheapest star that can be bought now, else the cheapest open one.
static func suggest(state: GameState, content: ContentDB) -> String:
	var best: String = ""
	var low: float = INF
	for id: String in content.dao_nodes:
		if DaoInfo.status(state, content, id) != "open":
			continue
		var cost: float = star_cost(content, id)
		if cost < low:
			low = cost
			best = id
	return best


static func mandate_ids(state: GameState) -> Array[String]:
	var out: Array[String] = []
	var ids: Variant = state.mandates.get("ids", [])
	if typeof(ids) == TYPE_ARRAY:
		for id: Variant in ids:
			out.append(str(id))
	return out


## Earned achievements first.
static func achievements(state: GameState, content: ContentDB) -> Array[String]:
	var got: Array[String] = []
	var rest: Array[String] = []
	for id: String in content.achievements:
		if bool(state.achievements.get(id, false)):
			got.append(id)
		else:
			rest.append(id)
	got.append_array(rest)
	return got


static func earned(state: GameState, content: ContentDB) -> int:
	var n: int = 0
	for id: String in content.achievements:
		if bool(state.achievements.get(id, false)):
			n += 1
	return n


static func codex_ready(state: GameState, content: ContentDB, category: String) -> int:
	var have: int = Codex.count(state, content, category)
	for step: Variant in Codex.steps(content):
		if Codex.status(state, content, category, int(step), have) == "ready":
			return int(step)
	return 0


static func codex_next(state: GameState, content: ContentDB, category: String) -> int:
	var have: int = Codex.count(state, content, category)
	for step: Variant in Codex.steps(content):
		if Codex.status(state, content, category, int(step), have) != "claimed":
			return int(step)
	return 0


## Found entries first, keeping data order inside each half.
static func codex_order(state: GameState, content: ContentDB, category: String) -> Array[String]:
	var got: Array[String] = []
	var rest: Array[String] = []
	for id: String in Codex.entries(content, category):
		if Codex.found(state, category, id):
			got.append(id)
		else:
			rest.append(id)
	got.append_array(rest)
	return got


static func gear_stats(content: ContentDB, def_id: String) -> Dictionary:
	var def: Dictionary = content.artifacts.get(def_id, {})
	return GearAdvice.stats(content, {"def_id": def_id, "rarity": def.get("rarity", "mortal")})


static func gear_region(content: ContentDB, def_id: String) -> String:
	var table: Dictionary = content.drops.get("regions", {})
	for id: String in table:
		if (table[id].get("artifacts", []) as Array).has(def_id):
			return id
	return ""


## Zero-based range of ladder rows to show around the player.
static func window(place: int, total: int, span: int) -> Vector2i:
	var from: int = clampi(place - 1 - span, 0, maxi(total - span * 2 - 1, 0))
	return Vector2i(from, mini(from + span * 2 + 1, total))
