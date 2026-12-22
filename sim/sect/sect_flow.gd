class_name SectFlow
extends RefCounted

## Join, missions, shop, master teaching, rivals, and leaving penalties.


static func unlocked(state: GameState, content: ContentDB) -> bool:
	var need: String = str(content.sect_tuning.get("unlock_realm", "foundation"))
	return content.realm_order(state.realm_id) >= content.realm_order(need)


static func owns(kind: String) -> bool:
	return (
		[
			"join_sect",
			"leave_sect",
			"refresh_board",
			"start_mission",
			"claim_mission",
			"buy_shop",
			"learn_technique",
			"start_rival",
		]
		. has(kind)
	)


static func handle(
	state: GameState, content: ContentDB, _rng: SimRng, command: SimCommand
) -> SimResult:
	var result: SimResult = SimResult.fail("error.unknown_command")
	match command.kind:
		"join_sect":
			result = join(state, content, str(command.payload.get("sect_id", "")))
		"leave_sect":
			result = leave(state, content)
		"refresh_board":
			result = refresh_board(state, content)
		"start_mission":
			result = start_mission(state, content, str(command.payload.get("mission_id", "")))
		"claim_mission":
			result = claim_mission(state, content)
		"buy_shop":
			result = buy_shop(state, content, str(command.payload.get("shop_id", "")))
		"learn_technique":
			result = learn(state, content, str(command.payload.get("technique_id", "")))
		"start_rival":
			result = start_rival(state, content)
	return result


static func join(state: GameState, content: ContentDB, sect_id: String) -> SimResult:
	if not unlocked(state, content):
		return SimResult.fail("error.sect_locked")
	if state.sect_id != "":
		return SimResult.fail("error.already_joined")
	if not content.sects.has(sect_id):
		return SimResult.fail("error.unknown_sect")
	state.sect_id = sect_id
	state.sect_rank = 0
	state.sect_board_roll += 1
	SectMissions.fill_board(state, content)
	return SimResult.success_data({"sect_id": sect_id})


static func leave(state: GameState, content: ContentDB) -> SimResult:
	if state.sect_id == "":
		return SimResult.fail("error.not_joined")
	var frac: float = float(content.sect_tuning.get("leave_stone_frac", 0.2))
	state.stones = maxf(state.stones * (1.0 - frac), 0.0)
	state.contribution = 0.0
	state.sect_id = ""
	state.sect_rank = 0
	state.sect_board.clear()
	state.sect_mission = ""
	state.sect_mission_left_s = 0.0
	state.pending_rival = false
	return SimResult.success()


static func refresh_board(state: GameState, content: ContentDB) -> SimResult:
	if state.sect_id == "":
		return SimResult.fail("error.not_joined")
	state.sect_board_roll += 1
	SectMissions.fill_board(state, content)
	return SimResult.success()


static func start_mission(state: GameState, content: ContentDB, mission_id: String) -> SimResult:
	var block: String = _mission_block(state, content, mission_id)
	if block != "":
		return SimResult.fail(block)
	var row: Dictionary = SectMissions.record(content, mission_id)
	state.sect_mission = mission_id
	var result: SimResult = SimResult.fail("error.unknown_mission")
	match str(row.get("kind", "")):
		"hunt":
			state.pending_fight = str(row.get("enemy_id", ""))
			result = SimResult.success_data(
				{"action": "fight", "enemy_id": state.pending_fight, "mission_id": mission_id}
			)
		"deliver":
			result = _deliver(state, content, row)
		"escort":
			state.sect_mission_left_s = float(row.get("seconds", 12.0))
			result = SimResult.success_data({"action": "escort", "mission_id": mission_id})
		_:
			state.sect_mission = ""
	return result


static func claim_mission(state: GameState, content: ContentDB) -> SimResult:
	if state.sect_mission == "":
		return SimResult.fail("error.unknown_mission")
	if state.sect_mission_left_s > 0.0:
		return SimResult.fail("ui.cave_building")
	var row: Dictionary = SectMissions.record(content, state.sect_mission)
	if str(row.get("kind", "")) != "escort":
		return SimResult.fail("error.unknown_mission")
	_grant(state, content, row)
	return SimResult.success()


static func buy_shop(state: GameState, content: ContentDB, shop_id: String) -> SimResult:
	if state.sect_id == "":
		return SimResult.fail("error.not_joined")
	var row: Dictionary = content.sect_shop.get(shop_id, {})
	if row.is_empty() or str(row.get("sect_id", "")) != state.sect_id:
		return SimResult.fail("error.unknown_item")
	if state.sect_rank < int(row.get("rank", 0)):
		return SimResult.fail("error.sect_rank")
	var cost: float = float(row.get("cost", 0.0))
	if state.contribution + 0.0001 < cost:
		return SimResult.fail("error.need_contribution")
	var item_id: String = str(row.get("item_id", ""))
	var amount: float = float(row.get("amount", 1.0))
	if not ItemBag.can_add(state, content, item_id, amount):
		return SimResult.fail("ui.bag_full")
	state.contribution = maxf(state.contribution - cost, 0.0)
	ItemBag.add(state, content, item_id, amount)
	return SimResult.success()


static func learn(state: GameState, content: ContentDB, technique_id: String) -> SimResult:
	if state.sect_id == "":
		return SimResult.fail("error.not_joined")
	var tech: Dictionary = content.techniques.get(technique_id, {})
	if tech.is_empty() or str(tech.get("sect_id", "")) != state.sect_id:
		return SimResult.fail("error.unknown_item")
	if state.known_techniques.has(technique_id):
		return SimResult.fail("error.already_learned")
	if state.sect_rank < int(tech.get("rank_needed", 0)):
		return SimResult.fail("error.sect_rank")
	var cost: float = float(tech.get("learn_cost", 0.0))
	if state.contribution + 0.0001 < cost:
		return SimResult.fail("error.need_contribution")
	state.contribution = maxf(state.contribution - cost, 0.0)
	state.known_techniques.append(technique_id)
	return SimResult.success_data({"technique_id": technique_id})


static func start_rival(state: GameState, content: ContentDB) -> SimResult:
	if state.sect_id == "":
		return SimResult.fail("error.not_joined")
	if state.pending_fight != "" or state.sect_mission != "":
		return SimResult.fail("error.mission_busy")
	var sect: Dictionary = content.sects.get(state.sect_id, {})
	state.pending_rival = true
	state.pending_fight = str(sect.get("rival_id", ""))
	return SimResult.success_data({"action": "fight", "enemy_id": state.pending_fight})


static func on_fight_end(
	state: GameState, content: ContentDB, victory: bool, mission_id: String, rival: bool
) -> void:
	if rival:
		state.pending_rival = false
		if victory:
			var gain: float = float(content.sect_tuning.get("rival_contribution", 36.0))
			state.contribution = maxf(state.contribution + gain, 0.0)
			state.sect_rival_done += 1
			_sync_rank(state, content)
		return
	if mission_id == "":
		return
	state.sect_mission = ""
	if not victory:
		return
	_grant(state, content, SectMissions.record(content, mission_id))


static func tick(state: GameState, content: ContentDB, seconds: float) -> void:
	if state.sect_mission == "" or state.sect_mission_left_s <= 0.0:
		_sync_rank(state, content)
		return
	state.sect_mission_left_s = maxf(state.sect_mission_left_s - seconds, 0.0)
	_sync_rank(state, content)


static func _deliver(state: GameState, content: ContentDB, row: Dictionary) -> SimResult:
	var item_id: String = str(row.get("item_id", ""))
	var amount: float = float(row.get("amount", 1.0))
	if not ItemBag.remove(state, item_id, amount):
		state.sect_mission = ""
		return SimResult.fail("error.need_item")
	_grant(state, content, row)
	return SimResult.success()


static func _grant(state: GameState, content: ContentDB, row: Dictionary) -> void:
	var gain: float = float(row.get("contribution", 0.0))
	state.contribution = maxf(state.contribution + gain, 0.0)
	state.sect_mission = ""
	state.sect_mission_left_s = 0.0
	_replace_board_slot(state, content, str(row.get("id", "")))
	_sync_rank(state, content)


static func _replace_board_slot(state: GameState, content: ContentDB, mission_id: String) -> void:
	var index: int = state.sect_board.find(mission_id)
	if index < 0:
		return
	state.sect_board.remove_at(index)
	state.sect_board_roll += 1
	SectMissions.top_up(state, content)


static func _sync_rank(state: GameState, content: ContentDB) -> void:
	if state.sect_id == "":
		return
	var raw: Variant = content.sect_tuning.get("rank_thresholds", [0, 40, 120, 280])
	if typeof(raw) != TYPE_ARRAY:
		return
	var rows: Array = raw
	var rank: int = 0
	for i: int in rows.size():
		if state.contribution + 0.0001 >= float(rows[i]):
			rank = i
	state.sect_rank = rank


static func _mission_block(state: GameState, content: ContentDB, mission_id: String) -> String:
	if state.sect_id == "":
		return "error.not_joined"
	if state.sect_mission != "" or state.pending_fight != "":
		return "error.mission_busy"
	if not state.sect_board.has(mission_id):
		return "error.unknown_mission"
	var row: Dictionary = SectMissions.record(content, mission_id)
	if row.is_empty():
		return "error.unknown_mission"
	if state.sect_rank < int(row.get("rank", 0)):
		return "error.sect_rank"
	return ""
