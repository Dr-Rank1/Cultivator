extends GutTest


func _content() -> ContentDB:
	var content: ContentDB = ContentDB.new()
	content.load_from_dir()
	return content


func _state(content: ContentDB) -> GameState:
	var sim: GameSim = GameSim.new(SimRng.new(11), ManualClock.new(), content)
	sim.prepare_new_life()
	sim.state.root_tier = "mixed"
	sim.apply_command(SimCommand.new("set_name", {"name": "Lin"}))
	sim.apply_command(SimCommand.new("choose_origin", {"origin_id": "orphan"}))
	sim.apply_command(SimCommand.new("begin_life"))
	sim.state.realm_id = "core_formation"
	return sim.state


func test_same_seed_same_graph() -> void:
	var content: ContentDB = _content()
	var a: Dictionary = RealmGraph.build(content, 42, 1)
	var b: Dictionary = RealmGraph.build(content, 42, 1)
	var c: Dictionary = RealmGraph.build(content, 99, 1)
	assert_eq(RealmGraph.fingerprint(a), RealmGraph.fingerprint(b))
	assert_ne(RealmGraph.fingerprint(a), RealmGraph.fingerprint(c))
	assert_gte(int(a.get("floors", 0)), 8)
	assert_lte(int(a.get("floors", 0)), 12)


func test_relic_validator_and_caps() -> void:
	var content: ContentDB = _content()
	var catalog: I18nCatalog = I18nCatalog.new()
	catalog.load_csv()
	var errors: Array[String] = RelicValidator.new().validate(content, catalog.keys)
	assert_eq(errors.size(), 0, str(errors))
	assert_eq(content.relics.size(), 40)


func test_run_saves_and_resumes() -> void:
	var content: ContentDB = _content()
	var state: GameState = _state(content)
	assert_true(RealmFlow.start(state, content, 1, 7).ok)
	var codec: SaveCodec = SaveCodec.new()
	var loaded: Variant = codec.decode(codec.encode(state))
	assert_not_null(loaded)
	assert_eq(int(loaded.realm_run.get("seed", 0)), 7)
	assert_eq(RealmGraph.fingerprint(loaded.realm_run), RealmGraph.fingerprint(state.realm_run))


func test_abandon_keeps_partial_rewards() -> void:
	var content: ContentDB = _content()
	var state: GameState = _state(content)
	var stones_before: float = state.stones
	assert_true(RealmFlow.start(state, content, 1, 3).ok)
	state.realm_run["marks"] = 10.0
	state.realm_run["index"] = 4
	assert_true(RealmFlow.abandon(state, content).ok)
	assert_gt(state.stones, stones_before)
	assert_eq(str(state.realm_run.get("phase", "")), "summary")
	assert_true(RealmFlow.close_summary(state).ok)
	assert_true(state.realm_run.is_empty())


func test_locked_before_core() -> void:
	var content: ContentDB = _content()
	var state: GameState = _state(content)
	state.realm_id = "foundation"
	assert_false(RealmFlow.start(state, content, 1, 1).ok)


func test_tier_two_needs_clear() -> void:
	var content: ContentDB = _content()
	var state: GameState = _state(content)
	assert_false(RealmFlow.start(state, content, 2, 1).ok)
	state.realm_tier_cleared = 1
	assert_true(RealmFlow.start(state, content, 2, 1).ok)


func test_bot_runs_and_records_seed() -> void:
	var content: ContentDB = _content()
	var row: Dictionary = RealmBot.run_one(content, 1, 21)
	assert_eq(int(row.get("seed", 0)), 21)
	assert_gt(float(row.get("seconds", 0.0)), 0.0)
