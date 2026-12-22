class_name CavePersist
extends RefCounted

## Save fields for the cave, garden, second furnace, and sect membership.


static func write(state: GameState) -> Dictionary:
	return {
		"cave_ranks": state.cave_ranks.duplicate(true),
		"cave_queue": state.cave_queue.duplicate(true),
		"garden_plots": state.garden_plots.duplicate(true),
		"furnace_recipe_b": state.furnace_recipe_b,
		"furnace_left_b": state.furnace_left_b,
		"furnace_quality_b": state.furnace_quality_b,
		"cave_notice": state.cave_notice,
		"technique_mastery": state.technique_mastery.duplicate(true),
		"sect_id": state.sect_id,
		"sect_rank": state.sect_rank,
		"sect_board": state.sect_board.duplicate(),
		"sect_board_roll": state.sect_board_roll,
		"sect_mission": state.sect_mission,
		"sect_mission_left_s": state.sect_mission_left_s,
		"sect_rival_done": state.sect_rival_done,
		"pending_rival": state.pending_rival,
	}


static func read(state: GameState, data: Dictionary) -> void:
	state.cave_ranks = _dict(data.get("cave_ranks", {}))
	state.cave_queue = _rows(data.get("cave_queue", []))
	state.garden_plots = _rows(data.get("garden_plots", []))
	state.furnace_recipe_b = str(data.get("furnace_recipe_b", ""))
	state.furnace_left_b = float(data.get("furnace_left_b", 0.0))
	state.furnace_quality_b = str(data.get("furnace_quality_b", ""))
	state.cave_notice = str(data.get("cave_notice", ""))
	state.technique_mastery = _dict(data.get("technique_mastery", {}))
	state.sect_id = str(data.get("sect_id", ""))
	state.sect_rank = int(data.get("sect_rank", 0))
	state.sect_board = _strings(data.get("sect_board", []))
	state.sect_board_roll = int(data.get("sect_board_roll", 0))
	state.sect_mission = str(data.get("sect_mission", ""))
	state.sect_mission_left_s = float(data.get("sect_mission_left_s", 0.0))
	state.sect_rival_done = int(data.get("sect_rival_done", 0))
	state.pending_rival = bool(data.get("pending_rival", false))


static func _dict(raw: Variant) -> Dictionary:
	if typeof(raw) != TYPE_DICTIONARY:
		return {}
	return (raw as Dictionary).duplicate(true)


static func _rows(raw: Variant) -> Array[Dictionary]:
	var rows: Array[Dictionary] = []
	if typeof(raw) != TYPE_ARRAY:
		return rows
	for item: Variant in raw:
		if typeof(item) == TYPE_DICTIONARY:
			rows.append((item as Dictionary).duplicate(true))
	return rows


static func _strings(raw: Variant) -> Array[String]:
	var values: Array[String] = []
	if typeof(raw) != TYPE_ARRAY:
		return values
	for item: Variant in raw:
		values.append(str(item))
	return values
