extends GutTest

var _db: ContentDB


func before_all() -> void:
	_db = ContentDB.new()
	_db.load_from_dir()


func _state(nodes: Array[String] = []) -> GameState:
	var state: GameState = GameState.new()
	state.life_started = true
	state.realm_id = "foundation"
	state.dao_nodes = nodes.duplicate()
	DaoTree.apply(state, _db)
	return state


func _duel(state: GameState) -> CombatSim:
	var combat: CombatSim = CombatSim.new(SimRng.new(3), _db)
	var loadout: Array[String] = ["basic_strike"]
	combat.start("dew_hare", loadout)
	ItemMods.apply_combat(combat, state, _db)
	return combat


func test_combat_nodes() -> void:
	var plain: CombatSim = _duel(_state())
	var boosted: CombatSim = _duel(_state(["combat_qi", "guard_1", "parry_1", "dodge_1", "auto_1"]))
	assert_almost_eq(boosted.tune().qi_regen, plain.tune().qi_regen * 1.1, 0.000001)
	assert_almost_eq(boosted.tune().guard_drain, plain.tune().guard_drain * 0.9, 0.000001)
	assert_eq(boosted.tune().parry_window, plain.tune().parry_window + 1)
	plain.apply_command("dodge")
	boosted.apply_command("dodge")
	assert_eq(boosted.state.player.dodge_cd, plain.state.player.dodge_cd - 1)
	var atk: float = boosted.state.player.atk
	boosted.tune().set_auto(boosted.state.player, true)
	boosted.tune().set_auto(boosted.state.player, true)
	assert_almost_eq(boosted.state.player.atk, atk * 0.75 / 0.7, 0.0001)
	boosted.tune().set_auto(boosted.state.player, false)
	assert_almost_eq(boosted.state.player.atk, atk, 0.0001)


func test_alchemy_and_garden_nodes() -> void:
	var plain: GameState = _state()
	var boosted: GameState = _state(["alchemy_1", "alchemy_2", "garden_1"])
	var before: float = AlchemyFlow.preview_use(plain, _db, "qi_pill")["next_toxicity"]
	var after: float = AlchemyFlow.preview_use(boosted, _db, "qi_pill")["next_toxicity"]
	assert_almost_eq(after, before - 2.0, 0.0001)
	for state: GameState in [plain, boosted]:
		state.toxicity = 50.0
		AlchemyFlow.tick(state, _db, 3600.0)
		state.cave_ranks["herb_garden"] = 1
		ItemBag.add(state, _db, "herbs", 1.0)
		assert_true(CaveFlow.plant_plot(state, _db, 0).ok)
	assert_almost_eq(boosted.toxicity, plain.toxicity - 2.0, 0.0001)
	assert_almost_eq(
		float(boosted.garden_plots[0]["left_s"]),
		float(plain.garden_plots[0]["left_s"]) * 0.9,
		0.001
	)


func test_wander_and_rest_nodes() -> void:
	var plain: GameState = _state()
	var boosted: GameState = _state(["wander_1", "secret_1"])
	for state: GameState in [plain, boosted]:
		state.realm_id = "body_tempering"
		state.wander_on = true
		WorldFlow.tick_wander(state, _db, SimRng.new(5), 80.0)
		WorldFlow.apply_offline_wander(state, _db, SimRng.new(5), 80.0)
		state.realm_run = {
			"nodes": [{"kind": "rest"}], "index": 0, "floors": 1, "phase": "map", "hp_ratio": 0.2
		}
		assert_true(RealmNodes.resolve_safe(state, _db, SimRng.new(5), "rest").ok)
	assert_gt(ItemBag.count(plain, "herbs"), 0.0)
	assert_almost_eq(ItemBag.count(boosted, "herbs"), ItemBag.count(plain, "herbs") * 1.1, 0.001)
	assert_almost_eq(boosted.stones, plain.stones * 1.1, 0.001)
	assert_almost_eq(
		float(boosted.realm_run["hp_ratio"]), float(plain.realm_run["hp_ratio"]) + 0.1, 0.0001
	)


func test_aging_and_breath_nodes() -> void:
	var plain: GameState = _state()
	var boosted: GameState = _state(["lifespan_1", "lifespan_2", "breath_1"])
	for mode: String in ["idle", "seclusion"]:
		assert_almost_eq(
			CultivationMath.age_months_per_second(boosted, _db, mode),
			CultivationMath.age_months_per_second(plain, _db, mode) * 0.9,
			0.000001
		)
	var late: float = _db.tuning_float("breath_good_s", 0.28) + 0.02
	for state: GameState in [plain, boosted]:
		state.breath_phase = late / _db.tuning_float("breath_period_s", 2.4)
	assert_eq(CultivationCmds.breath_tap(plain, _db, EventLog.new()).data["grade"], "miss")
	assert_eq(CultivationCmds.breath_tap(boosted, _db, EventLog.new()).data["grade"], "good")


func test_event_and_reroll_nodes() -> void:
	var boosted: GameState = _state(["karma_1", "insight_1", "reroll_1"])
	var api: EventAPI = EventAPI.new(boosted, _db)
	api.add_karma(-10.0)
	assert_almost_eq(boosted.karma, -8.5, 0.0001)
	api.add_karma(10.0)
	assert_almost_eq(boosted.karma, 1.5, 0.0001)
	api.add_insight(10.0)
	assert_almost_eq(boosted.insight, 11.5, 0.0001)
	var next: GameState = LifeFlow.karmic_return(
		boosted, SimRng.new(1), _db, ManualClock.new(), EventLog.new()
	)
	assert_eq(next.rerolls_left, int(_db.tuning_float("root_free_rerolls", 3.0)) + 1)


func test_node_info_and_layout() -> void:
	var state: GameState = _state(["qi_1"])
	assert_eq(DaoInfo.status(state, _db, "qi_1"), "owned")
	assert_eq(DaoInfo.status(state, _db, "qi_2"), "open")
	assert_eq(DaoInfo.status(state, _db, "qi_3"), "sealed")
	assert_eq(DaoInfo.effects(_db, "guard_1")[0]["value"], 10.0)
	assert_almost_eq(float(DaoInfo.effects(_db, "parry_1")[0]["value"]), 0.1, 0.0001)
	assert_eq(DaoInfo.effects(_db, "origin_hermit")[0]["arg_key"], "origin.hermit")
	var ids: Array = _db.dao_nodes.keys()
	for i: int in ids.size():
		for j: int in range(i + 1, ids.size()):
			var gap: Vector2 = (DaoInfo.position(_db, ids[i]) - DaoInfo.position(_db, ids[j])).abs()
			assert_true(gap.x >= 230.0 or gap.y >= 180.0, "%s overlaps %s" % [ids[i], ids[j]])
