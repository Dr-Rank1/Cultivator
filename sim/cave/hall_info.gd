class_name HallInfo
extends RefCounted

## Read-only queries for the cave and sect screens.


static func job(state: GameState, content: ContentDB, id: String) -> Dictionary:
	for row: Dictionary in state.cave_queue:
		if str(row.get("id", "")) == id:
			var cost: Dictionary = CaveFlow.rank_row(
				content.cave_buildings.get(id, {}), int(row.get("rank", 1))
			)
			var left: float = float(row.get("left_s", 0.0))
			return {"left": left, "ratio": 1.0 - left / maxf(float(cost.get("seconds", 22)), 1.0)}
	return {}


static func max_rank(content: ContentDB, id: String) -> int:
	return int((content.cave_buildings.get(id, {}) as Dictionary).get("max_rank", 1))


static func next_cost(state: GameState, content: ContentDB, id: String) -> Dictionary:
	return CaveFlow.rank_row(content.cave_buildings.get(id, {}), CaveFlow.rank_of(state, id) + 1)


static func build_block(state: GameState, content: ContentDB, id: String) -> String:
	if not job(state, content, id).is_empty():
		return "ui.under_way"
	if next_cost(state, content, id).is_empty():
		return "ui.max_rank"
	return CaveFlow.build_block(state, content, id)


## The lowest-ranked building that can still grow, preferring one that can start now.
static func suggest(state: GameState, content: ContentDB) -> String:
	var best: String = ""
	var low: int = 999
	for id: String in content.cave_buildings:
		var block: String = build_block(state, content, id)
		if block in ["ui.under_way", "ui.max_rank"]:
			continue
		var score: int = CaveFlow.rank_of(state, id) + (0 if block == "" else 100)
		if score < low:
			low = score
			best = id
	return best


## What a building gives at a rank, as [unit, value].
static func gain(content: ContentDB, id: String, rank: int) -> Array:
	match id:
		"spirit_array":
			return ["pct", rank * float(content.cave_tuning.get("spirit_array_qi_per_rank", 0.05))]
		"herb_garden":
			return ["plots", mini(rank, int(content.cave_tuning.get("garden_plots_max", 3)))]
		"library":
			return ["mastery", rank * float(content.cave_tuning.get("mastery_per_hour", 1.0))]
		"alchemy_furnace":
			return ["slots", 2 if rank >= 1 else 1]
	return ["refine", 0 if rank >= 1 else 1]


## "empty", "growing", or "ready".
static func plot(state: GameState, i: int) -> String:
	var row: Dictionary = state.garden_plots[i]
	if str(row.get("herb", "")) == "":
		return "empty"
	return "growing" if float(row.get("left_s", 0.0)) > 0.0 else "ready"


static func plots(state: GameState) -> Array[String]:
	var out: Array[String] = []
	for i: int in state.garden_plots.size():
		out.append(plot(state, i))
	return out


static func plot_left(state: GameState, i: int) -> float:
	return float(state.garden_plots[i].get("left_s", 0.0))


static func queued(state: GameState) -> Array[String]:
	var out: Array[String] = []
	for row: Dictionary in state.cave_queue:
		out.append(str(row.get("id", "")))
	return out


static func mission_block(state: GameState, content: ContentDB, id: String) -> String:
	var block: String = SectFlow._mission_block(state, content, id)
	var row: Dictionary = SectMissions.record(content, id)
	if block == "" and str(row.get("kind", "")) == "deliver":
		if ItemBag.count(state, str(row.get("item_id", ""))) < float(row.get("amount", 1)):
			return "error.need_item"
	return block


static func first_mission(state: GameState, content: ContentDB) -> String:
	for id: String in state.sect_board:
		if mission_block(state, content, id) == "":
			return id
	return ""


static func price_block(state: GameState, rank: int, cost: float) -> String:
	if state.sect_rank < rank:
		return "error.sect_rank"
	return "error.need_contribution" if state.contribution + 0.0001 < cost else ""


static func of_sect(state: GameState, table: Dictionary) -> Array[String]:
	var out: Array[String] = []
	for id: String in table:
		if state.sect_id != "" and str(table[id].get("sect_id", "")) == state.sect_id:
			out.append(id)
	return out


## Contribution needed for the next rank, or 0 at the top.
static func next_rank(state: GameState, content: ContentDB) -> float:
	var rows: Array = content.sect_tuning.get("rank_thresholds", [])
	return float(rows[state.sect_rank + 1]) if state.sect_rank + 1 < rows.size() else 0.0


static func rival_pay(content: ContentDB) -> float:
	return float(content.sect_tuning.get("rival_contribution", 36.0))
