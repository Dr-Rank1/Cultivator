class_name SectMissions
extends RefCounted

## Deterministic mission board picks from the life seed and board roll.


static func fill_board(state: GameState, content: ContentDB) -> void:
	state.sect_board.clear()
	top_up(state, content)


static func top_up(state: GameState, content: ContentDB) -> void:
	if state.sect_id == "":
		return
	var pool: Array[String] = _eligible(state, content)
	if pool.is_empty():
		return
	var rng: SimRng = SimRng.new(state.seed + state.sect_board_roll * 17 + state.sect_id.hash())
	var size: int = int(content.sect_tuning.get("board_size", 3))
	var guard: int = 0
	while state.sect_board.size() < size and guard < 40:
		guard += 1
		var pick: String = pool[rng.randi_range(0, pool.size() - 1)]
		if state.sect_board.has(pick) and state.sect_board.size() < pool.size():
			continue
		if not state.sect_board.has(pick):
			state.sect_board.append(pick)


static func record(content: ContentDB, mission_id: String) -> Dictionary:
	return content.sect_missions.get(mission_id, {})


static func _eligible(state: GameState, content: ContentDB) -> Array[String]:
	var pool: Array[String] = []
	for mission_id: String in content.sect_missions.keys():
		var row: Dictionary = content.sect_missions[mission_id]
		if str(row.get("sect_id", "")) != state.sect_id:
			continue
		if int(row.get("rank", 0)) > state.sect_rank:
			continue
		pool.append(mission_id)
	pool.sort()
	return pool
