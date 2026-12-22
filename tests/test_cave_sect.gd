extends GutTest


func _content() -> ContentDB:
	var content: ContentDB = ContentDB.new()
	content.load_from_dir()
	return content


func _sim(seed_value: int = 3) -> GameSim:
	var sim: GameSim = GameSim.new(SimRng.new(seed_value), ManualClock.new(), _content())
	sim.prepare_new_life()
	sim.state.root_tier = "mixed"
	sim.apply_command(SimCommand.new("set_name", {"name": "Lin"}))
	sim.apply_command(SimCommand.new("choose_origin", {"origin_id": "orphan"}))
	sim.apply_command(SimCommand.new("begin_life"))
	sim.state.realm_id = "foundation"
	sim.state.stones = 80.0
	sim.state.herbs = 4.0
	ItemBag.add(sim.state, _content(), "herbs", 4.0)
	return sim


func test_construction_online_matches_offline() -> void:
	var online: GameSim = _sim()
	var offline: GameSim = _sim()
	var start: SimCommand = SimCommand.new("start_build", {"building_id": "spirit_array"})
	assert_true(online.apply_command(start).ok)
	assert_true(offline.apply_command(start).ok)
	online.advance(22.0)
	offline.advance_mode(22.0, "offline")
	assert_eq(int(online.state.cave_ranks.get("spirit_array", 0)), 1)
	assert_eq(int(offline.state.cave_ranks.get("spirit_array", 0)), 1)
	assert_eq(online.state.cave_queue.size(), 0)
	assert_eq(offline.state.cave_queue.size(), 0)
	assert_almost_eq(online.state.spirit_array_bonus, 0.05, 0.0001)
	assert_almost_eq(offline.state.spirit_array_bonus, 0.05, 0.0001)


func test_mission_board_is_deterministic() -> void:
	var first: GameSim = _sim(11)
	var second: GameSim = _sim(11)
	assert_true(first.apply_command(SimCommand.new("join_sect", {"sect_id": "azure_sword"})).ok)
	assert_true(second.apply_command(SimCommand.new("join_sect", {"sect_id": "azure_sword"})).ok)
	assert_eq(first.state.sect_board, second.state.sect_board)
	assert_eq(first.state.sect_board.size(), 3)


func test_rank_gating_blocks_elder_technique() -> void:
	var sim: GameSim = _sim()
	assert_true(sim.apply_command(SimCommand.new("join_sect", {"sect_id": "azure_sword"})).ok)
	sim.state.contribution = 200.0
	var blocked: SimResult = sim.apply_command(
		SimCommand.new("learn_technique", {"technique_id": "heaven_sheath"})
	)
	assert_false(blocked.ok)
	assert_eq(blocked.error_key, "error.sect_rank")
	sim.state.contribution = 20.0
	SectFlow.tick(sim.state, _content(), 0.0)
	var learned: SimResult = sim.apply_command(
		SimCommand.new("learn_technique", {"technique_id": "azure_cut"})
	)
	assert_true(learned.ok)
	assert_true(sim.state.known_techniques.has("azure_cut"))


func test_leave_sect_applies_stone_penalty() -> void:
	var sim: GameSim = _sim()
	sim.state.stones = 100.0
	assert_true(sim.apply_command(SimCommand.new("join_sect", {"sect_id": "jade_furnace"})).ok)
	sim.state.stones = 100.0
	sim.state.contribution = 40.0
	assert_true(sim.apply_command(SimCommand.new("leave_sect")).ok)
	assert_eq(sim.state.sect_id, "")
	assert_eq(sim.state.contribution, 0.0)
	assert_almost_eq(sim.state.stones, 80.0, 0.0001)
	assert_true(sim.apply_command(SimCommand.new("join_sect", {"sect_id": "iron_mountain"})).ok)


func test_resources_never_go_negative() -> void:
	var sim: GameSim = _sim()
	sim.state.stones = 4.0
	var failed: SimResult = sim.apply_command(
		SimCommand.new("start_build", {"building_id": "spirit_array"})
	)
	assert_false(failed.ok)
	assert_true(sim.state.stones >= 0.0)
	assert_true(sim.apply_command(SimCommand.new("join_sect", {"sect_id": "azure_sword"})).ok)
	sim.state.contribution = 2.0
	var shop: SimResult = sim.apply_command(SimCommand.new("buy_shop", {"shop_id": "azure_shop_1"}))
	assert_false(shop.ok)
	assert_true(sim.state.contribution >= 0.0)
	assert_true(sim.state.stones >= 0.0)


func test_cave_stays_locked_before_foundation() -> void:
	var sim: GameSim = _sim()
	sim.state.realm_id = "qi_condensation"
	var blocked: SimResult = sim.apply_command(
		SimCommand.new("start_build", {"building_id": "herb_garden"})
	)
	assert_false(blocked.ok)
	assert_eq(blocked.error_key, "error.cave_locked")
