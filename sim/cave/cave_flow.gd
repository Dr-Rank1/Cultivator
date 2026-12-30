class_name CaveFlow
extends RefCounted

## Cave unlock, construction queue, garden plots, and library mastery.


static func unlocked(state: GameState, content: ContentDB) -> bool:
	var need: String = str(content.cave_tuning.get("unlock_realm", "foundation"))
	return content.realm_order(state.realm_id) >= content.realm_order(need)


static func rank_of(state: GameState, building_id: String) -> int:
	return int(state.cave_ranks.get(building_id, 0))


static func furnace_slots(state: GameState, content: ContentDB) -> int:
	if not unlocked(state, content):
		return 1
	return 2 if rank_of(state, "alchemy_furnace") >= 1 else 1


static func refine_cost(state: GameState) -> float:
	return 0.0 if rank_of(state, "forge") >= 1 else 1.0


static func owns(kind: String) -> bool:
	return ["start_build", "plant_plot", "harvest_plot"].has(kind)


static func handle(state: GameState, content: ContentDB, command: SimCommand) -> SimResult:
	match command.kind:
		"start_build":
			return start_build(state, content, str(command.payload.get("building_id", "")))
		"plant_plot":
			return plant_plot(state, content, int(command.payload.get("index", 0)))
		"harvest_plot":
			return harvest_plot(state, content, int(command.payload.get("index", 0)))
		_:
			return SimResult.fail("error.unknown_command")


static func start_build(state: GameState, content: ContentDB, building_id: String) -> SimResult:
	var block: String = _build_block(state, content, building_id)
	if block != "":
		return SimResult.fail(block)
	var building: Dictionary = content.cave_buildings.get(building_id, {})
	var next_rank: int = rank_of(state, building_id) + 1
	var cost: Dictionary = _rank_row(building, next_rank)
	var stones: float = float(cost.get("stones", 0.0))
	state.stones = maxf(state.stones - stones, 0.0)
	(
		state
		. cave_queue
		. append(
			{
				"id": building_id,
				"rank": next_rank,
				"left_s": float(cost.get("seconds", 22.0)),
			}
		)
	)
	return SimResult.success_data({"building_id": building_id, "rank": next_rank})


static func plant_plot(state: GameState, content: ContentDB, index: int) -> SimResult:
	_ensure_plots(state, content)
	if rank_of(state, "herb_garden") < 1:
		return SimResult.fail("error.garden_locked")
	if index < 0 or index >= state.garden_plots.size():
		return SimResult.fail("error.plot_busy")
	var plot: Dictionary = state.garden_plots[index]
	if str(plot.get("herb", "")) != "":
		return SimResult.fail("error.plot_busy")
	if not ItemBag.remove(state, "herbs", 1.0):
		return SimResult.fail("ui.need_herbs")
	var minutes: float = float(content.cave_tuning.get("herb_grow_minutes", 30.0))
	plot["herb"] = "herbs"
	plot["left_s"] = minutes * 60.0 * (1.0 + DaoTree.bonus(state, content, "grow_time"))
	state.garden_plots[index] = plot
	return SimResult.success()


static func harvest_plot(state: GameState, content: ContentDB, index: int) -> SimResult:
	_ensure_plots(state, content)
	if index < 0 or index >= state.garden_plots.size():
		return SimResult.fail("error.plot_busy")
	var plot: Dictionary = state.garden_plots[index]
	if str(plot.get("herb", "")) == "" or float(plot.get("left_s", 0.0)) > 0.0:
		return SimResult.fail("error.plot_busy")
	ItemBag.add(state, content, str(plot.get("herb", "herbs")), 2.0)
	plot["herb"] = ""
	plot["left_s"] = 0.0
	state.garden_plots[index] = plot
	return SimResult.success()


static func tick(state: GameState, content: ContentDB, seconds: float) -> void:
	if seconds <= 0.0 or not state.life_started:
		return
	_tick_queue(state, content, seconds)
	_tick_garden(state, seconds)
	_tick_library(state, content, seconds)
	_ensure_plots(state, content)
	_sync_array(state, content)


static func _tick_queue(state: GameState, content: ContentDB, seconds: float) -> void:
	var left: float = seconds
	while left > 0.0 and not state.cave_queue.is_empty():
		var job: Dictionary = state.cave_queue[0]
		var remain: float = float(job.get("left_s", 0.0))
		if remain > left:
			job["left_s"] = remain - left
			state.cave_queue[0] = job
			return
		left -= remain
		var building_id: String = str(job.get("id", ""))
		state.cave_ranks[building_id] = int(job.get("rank", 1))
		state.cave_queue.remove_at(0)
		state.cave_notice = building_id
		_sync_array(state, content)


static func _tick_garden(state: GameState, seconds: float) -> void:
	for i: int in state.garden_plots.size():
		var plot: Dictionary = state.garden_plots[i]
		if str(plot.get("herb", "")) == "":
			continue
		plot["left_s"] = maxf(float(plot.get("left_s", 0.0)) - seconds, 0.0)
		state.garden_plots[i] = plot


static func _tick_library(state: GameState, content: ContentDB, seconds: float) -> void:
	var rank: int = rank_of(state, "library")
	if rank <= 0:
		return
	var per_hour: float = float(content.cave_tuning.get("mastery_per_hour", 1.0))
	var gain: float = per_hour * float(rank) * seconds / 3600.0
	for technique_id: String in state.known_techniques:
		var have: float = float(state.technique_mastery.get(technique_id, 0.0))
		state.technique_mastery[technique_id] = have + gain


static func _ensure_plots(state: GameState, content: ContentDB) -> void:
	var want: int = mini(
		rank_of(state, "herb_garden"), int(content.cave_tuning.get("garden_plots_max", 3))
	)
	while state.garden_plots.size() < want:
		state.garden_plots.append({"herb": "", "left_s": 0.0})


static func _sync_array(state: GameState, content: ContentDB) -> void:
	var per: float = float(content.cave_tuning.get("spirit_array_qi_per_rank", 0.05))
	state.spirit_array_bonus = float(rank_of(state, "spirit_array")) * per


static func _build_block(state: GameState, content: ContentDB, building_id: String) -> String:
	if not unlocked(state, content):
		return "error.cave_locked"
	var building: Dictionary = content.cave_buildings.get(building_id, {})
	if building.is_empty() or _queued(state, building_id):
		return "error.unknown_building"
	var next_rank: int = rank_of(state, building_id) + 1
	if next_rank > int(building.get("max_rank", 1)):
		return "error.unknown_building"
	var cap: int = int(content.cave_tuning.get("queue_cap", 2))
	if state.cave_queue.size() >= cap:
		return "ui.queue_full"
	var cost: Dictionary = _rank_row(building, next_rank)
	if state.stones + 0.0001 < float(cost.get("stones", 0.0)):
		return "ui.need_stones"
	return ""


static func _queued(state: GameState, building_id: String) -> bool:
	for job: Dictionary in state.cave_queue:
		if str(job.get("id", "")) == building_id:
			return true
	return false


static func _rank_row(building: Dictionary, rank: int) -> Dictionary:
	var rows: Variant = building.get("ranks", [])
	if typeof(rows) != TYPE_ARRAY:
		return {}
	for row_raw: Variant in rows:
		if typeof(row_raw) != TYPE_DICTIONARY:
			continue
		var row: Dictionary = row_raw
		if int(row.get("rank", 0)) == rank:
			return row
	return {}
