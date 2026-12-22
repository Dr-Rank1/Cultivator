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


func test_explain_lists_every_qi_source() -> void:
	var sim: GameSim = _sim()
	sim.state.pill_qi_mult = 1.25
	var stack: ModifierStack = ItemMods.from_state(sim.state, _content())
	var lines: Array[Dictionary] = stack.explain("qi_gain")
	var sources: Array[String] = []
	for row: Dictionary in lines:
		sources.append(str(row.get("source", "")))
	assert_true(sources.has("pill"))
	assert_true(sources.has("injury"))
	assert_true(sources.has("spirit_array"))
	assert_true(sources.has("dao_tree"))
	assert_true(sources.has("harmony"))


func test_artifact_qi_shows_in_explain_and_rate() -> void:
	var sim: GameSim = _sim()
	var before: float = sim.qi_per_second()
	var uid: String = ArtifactFlow.grant(sim.state, _content(), "copper_ring", SimRng.new(2))
	assert_true(sim.apply_command(SimCommand.new("equip_artifact", {"uid": uid})).ok)
	var stack: ModifierStack = ItemMods.from_state(sim.state, _content())
	var found: bool = false
	for row: Dictionary in stack.explain("qi_gain"):
		if str(row.get("source", "")).begins_with("artifact.copper_ring"):
			found = true
	assert_true(found)
	assert_gt(sim.qi_per_second(), before)


func test_toxicity_curve_matches_gdd() -> void:
	var content: ContentDB = _content()
	assert_almost_eq(AlchemyMath.effect_mult(0.0, content), 1.0, 0.0001)
	assert_almost_eq(AlchemyMath.effect_mult(100.0, content), 0.25, 0.0001)
	assert_almost_eq(AlchemyMath.effect_mult(50.0, content), 0.625, 0.0001)
	var decayed: float = AlchemyMath.decay(16.0, 3600.0, content)
	assert_almost_eq(decayed, 8.0, 0.0001)


func test_pill_preview_warns_before_use() -> void:
	var sim: GameSim = _sim()
	ItemBag.add(sim.state, _content(), "qi_pill", 1.0)
	sim.state.toxicity = 55.0
	var preview: Dictionary = AlchemyFlow.preview_use(sim.state, _content(), "qi_pill")
	assert_true(bool(preview.get("warn", false)))
	assert_lt(float(preview.get("predicted", 1.0)), 0.25)


func test_inventory_full_and_stack_limit() -> void:
	var sim: GameSim = _sim()
	var content: ContentDB = _content()
	sim.state.bag_capacity = 1
	assert_true(ItemBag.add(sim.state, content, "herbs", 2.0))
	assert_false(ItemBag.add(sim.state, content, "bitterleaf", 1.0))
	sim.state.bag_capacity = 24
	assert_false(ItemBag.add(sim.state, content, "qi_pill", 21.0))
	assert_true(ItemBag.add(sim.state, content, "qi_pill", 20.0))


func test_loot_rates_follow_weights() -> void:
	var table: Dictionary = _content().loot_tables["tier1"]
	var rng: SimRng = SimRng.new(11)
	var stones: int = 0
	var runs: int = 4000
	for _i: int in runs:
		var rolled: Dictionary = LootRoll.roll(table, rng)
		if str(rolled.get("item", "")) == "stones":
			stones += 1
	var rate: float = float(stones) / float(runs)
	assert_almost_eq(rate, 0.50, 0.04)


func test_brew_and_furnace_completes_offline() -> void:
	var sim: GameSim = _sim()
	sim.state.realm_id = "qi_condensation"
	ItemBag.add(sim.state, _content(), "herbs", 3.0)
	ItemBag.add(sim.state, _content(), "cloudmoss", 1.0)
	assert_true(sim.apply_command(SimCommand.new("brew", {"recipe_id": "qi_pill"})).ok)
	sim.advance_mode(12.0, "offline")
	assert_eq(ItemBag.count(sim.state, "qi_pill"), 1.0)
	assert_eq(sim.state.furnace_recipe, "")


func test_save_v1_herbs_migrate_into_bag() -> void:
	var loaded: GameState = GameState.from_dict(
		{"save_version": 1, "herbs": 6.0, "foundation_pills": 1, "talismans": 2}
	)
	assert_eq(loaded.herbs, 6.0)
	assert_eq(ItemBag.count(loaded, "herbs"), 6.0)
	assert_eq(loaded.foundation_pills, 1)
	assert_eq(loaded.talismans, 2)
	assert_eq(loaded.save_version, 1)
