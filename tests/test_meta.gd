extends GutTest


func _content() -> ContentDB:
	var content: ContentDB = ContentDB.new()
	content.load_from_dir()
	return content


func _sim(seed_value: int = 1) -> GameSim:
	var sim: GameSim = GameSim.new(SimRng.new(seed_value), ManualClock.new(), _content())
	sim.prepare_new_life()
	sim.state.root_tier = "mixed"
	sim.apply_command(SimCommand.new("set_name", {"name": "Lin"}))
	sim.apply_command(SimCommand.new("choose_origin", {"origin_id": "orphan"}))
	sim.apply_command(SimCommand.new("begin_life"))
	return sim


func test_dao_graph_and_respec_refund() -> void:
	var content: ContentDB = _content()
	assert_true(DaoTree.graph_ok(content))
	var sim: GameSim = _sim()
	sim.state.dao_insight = 20.0
	assert_true(sim.apply_command(SimCommand.new("dao_buy", {"node_id": "qi_1"})).ok)
	assert_almost_eq(sim.state.dao_qi_bonus, 0.05, 0.0001)
	assert_false(sim.apply_command(SimCommand.new("dao_buy", {"node_id": "qi_3"})).ok)
	var before: float = sim.state.dao_insight
	assert_true(sim.apply_command(SimCommand.new("dao_respec")).ok)
	assert_almost_eq(sim.state.dao_insight, before + 4.0, 0.0001)
	assert_eq(sim.state.dao_nodes.size(), 0)


func test_reincarnation_carries_meta_without_minting_stones() -> void:
	var sim: GameSim = _sim()
	sim.state.realm_id = "core_formation"
	sim.state.stage_index = 1
	sim.state.tribulation_insight = 20
	sim.state.karma = 10.0
	sim.state.stones = 77.0
	sim.state.dao_insight = 3.0
	sim.state.achievements["first_breath"] = true
	sim.state.bestiary["dew_hare"] = true
	var gain: float = Reincarnation.insight_gain(sim.state, _content())
	assert_almost_eq(gain, 4.0 * 10.0 + 23.0 * 2.0 + 2.0 + 0.5, 0.0001)
	assert_true(sim.apply_command(SimCommand.new("reincarnate")).ok)
	assert_eq(str(sim.state.last_life.get("name", "")), "Lin")
	assert_eq(str(sim.state.last_life.get("realm_id", "")), "core_formation")
	assert_eq(int(sim.state.last_life.get("bestiary", 0)), 1)
	assert_false(sim.state.life_started)
	assert_almost_eq(sim.state.dao_insight, 3.0 + gain, 0.0001)
	assert_true(bool(sim.state.achievements.get("first_breath", false)))
	assert_true(bool(sim.state.bestiary.get("dew_hare", false)))
	assert_true(sim.state.stones < 77.0)
	sim.apply_command(SimCommand.new("set_name", {"name": "Lin"}))
	sim.apply_command(SimCommand.new("choose_origin", {"origin_id": "orphan"}))
	assert_true(sim.apply_command(SimCommand.new("begin_life")).ok)
	assert_true(sim.state.stones < 77.0)


func test_second_life_start_stones_from_dao() -> void:
	var sim: GameSim = _sim()
	sim.state.dao_insight = 5.0
	assert_true(sim.apply_command(SimCommand.new("dao_buy", {"node_id": "start_stones"})).ok)
	sim.state.realm_id = "core_formation"
	assert_true(sim.apply_command(SimCommand.new("reincarnate")).ok)
	sim.apply_command(SimCommand.new("set_name", {"name": "Lin"}))
	sim.apply_command(SimCommand.new("choose_origin", {"origin_id": "orphan"}))
	assert_true(sim.apply_command(SimCommand.new("begin_life")).ok)
	assert_true(sim.state.stones >= 40.0)


func test_karmic_return_keeps_meta_before_core() -> void:
	var sim: GameSim = _sim()
	sim.state.dead = true
	sim.state.dao_insight = 6.0
	sim.state.codex["mei_herbs"] = true
	assert_true(sim.apply_command(SimCommand.new("karmic_return")).ok)
	assert_almost_eq(sim.state.dao_insight, 6.0, 0.0001)
	assert_true(bool(sim.state.codex.get("mei_herbs", false)))


func test_achievement_idempotent() -> void:
	var sim: GameSim = _sim()
	sim.state.breath_count = 1
	var first: Array[String] = Achievements.evaluate(sim.state, _content())
	var stones: float = sim.state.stones
	var second: Array[String] = Achievements.evaluate(sim.state, _content())
	assert_true(first.has("first_breath"))
	assert_eq(second.size(), 0)
	assert_almost_eq(sim.state.stones, stones, 0.0001)


func test_mandate_timezone_dst_and_clock_back() -> void:
	var content: ContentDB = _content()
	var state: GameState = GameState.new()
	var utc_late: float = 1704150000.0
	assert_ne(Mandates.day_key(utc_late, 0), Mandates.day_key(utc_late, 3 * 3600))
	Mandates.refresh(state, content, utc_late, 0)
	var day: String = str(state.mandates.get("day", ""))
	Mandates.refresh(state, content, utc_late - 90000.0, 0)
	assert_eq(str(state.mandates.get("day", "")), day)
	var dst_edge: float = 1709958600.0
	assert_ne(Mandates.day_key(dst_edge, -5 * 3600), Mandates.day_key(dst_edge, -4 * 3600))


func test_save_import_rejects_tamper() -> void:
	var codec: SaveCodec = SaveCodec.new()
	var encoded: String = codec.encode(_sim().snapshot())
	assert_not_null(codec.decode(encoded))
	var tampered: String = encoded.replace("Lin", "Xxx")
	assert_eq(codec.decode(tampered), null)
	assert_eq(codec.decode("not a save"), null)


func test_locked_origins_and_tutorial_skip() -> void:
	var sim: GameSim = _sim()
	sim.state.life_started = false
	var locked: SimResult = sim.apply_command(
		SimCommand.new("choose_origin", {"origin_id": "wanderer"})
	)
	assert_false(locked.ok)
	sim.state.life_started = true
	assert_true(sim.apply_command(SimCommand.new("tutorial_skip")).ok)
	assert_true(sim.state.tutorial_done)
