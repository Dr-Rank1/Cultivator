extends GutTest

var db: ContentDB
var sim: GameSim
var s: GameState


func before_all() -> void:
	db = ContentDB.new()
	db.load_from_dir()


func before_each() -> void:
	sim = GameSim.new(SimRng.new(3), ManualClock.new(), db)
	sim.prepare_new_life()
	sim.apply_command(SimCommand.new("set_name", {"name": "Lin"}))
	sim.apply_command(SimCommand.new("choose_origin", {"origin_id": "orphan"}))
	sim.apply_command(SimCommand.new("begin_life"))
	s = sim.state


func test_life_info() -> void:
	assert_eq(LifeInfo.lock_key(s, db, "cave"), "ui.cave_locked")
	s.qi = 0.0
	assert_eq(LifeInfo.home_action(s, db), "meditate")
	s.qi = sim.stage_cost()
	assert_eq(LifeInfo.home_action(s, db), "break")
	s.stage_index = db.stage_count(s.realm_id)
	s.qi = db.gate_qi(s.realm_id)
	assert_eq(LifeInfo.home_action(s, db), "trial")
	s.age_years = s.lifespan_years * 0.95
	assert_true(LifeInfo.low_life(s, db))
	var gain: Dictionary = LifeInfo.ascent(db, "body_tempering", "qi_condensation")
	assert_gt(float(gain["hp_to"]), float(gain["hp_from"]))
	var loot: Dictionary = {
		"item": "herbs",
		"amount": 2,
		"stones": 5,
		"bonus": [{"kind": "technique", "id": "x"}, {"kind": "item", "id": "herbs"}],
	}
	assert_eq(LifeInfo.loot_items(loot), {"herbs": 3.0, "stones": 5.0})
	assert_eq(LifeInfo.loot_taught(loot), ["x"] as Array[String])


func test_world_info() -> void:
	var region: String = WorldInfo.newest(s, db)
	assert_eq(region, "misty_woods")
	var pick: String = WorldInfo.suggest(s, db, region)
	assert_eq(WorldInfo.region_of(db, pick), region)
	assert_eq(WorldMath.block_key(s, db, pick), "")
	s.region_progress[region] = 99
	assert_eq(WorldInfo.lit(s, db, region), 1.0)
	assert_eq(WorldInfo.lit(s, db, db.region_order[-1]), 0.0)
	assert_true(CombatInfo.is_boss(db, WorldInfo.sparring(db, s.realm_id)[-1]))


func test_bag_hall_and_meta_info() -> void:
	LootRoll.grant(s, "heal_pill", 2.0)
	assert_has(BagInfo.usable(s, db), "heal_pill")
	assert_false(BagInfo.is_full(s))
	s.realm_id = "foundation"
	s.cave_ranks["herb_garden"] = 1
	LootRoll.grant(s, "herbs", 5.0)
	CaveFlow.plant_plot(s, db, 0)
	assert_eq(HallInfo.plot(s, 0), "growing")
	CaveFlow.tick(s, db, 99999.0)
	assert_eq(HallInfo.plot(s, 0), "ready")
	SectFlow.join(s, db, "azure_sword")
	SectFlow.tick(s, db, 1.0)
	var mission: String = HallInfo.first_mission(s, db)
	if mission != "":
		assert_eq(HallInfo.mission_block(s, db, mission), "")
	assert_eq(MetaInfo.window(1, 100, 3), Vector2i(0, 7))
	assert_eq(MetaInfo.window(100, 100, 3), Vector2i(93, 100))
	s.dao_insight = 100.0
	assert_eq(DaoTree.can_buy(s, db, MetaInfo.suggest(s, db)), "")


func test_combat_info() -> void:
	var duel: CombatSim = CombatSim.new(SimRng.new(1), db)
	duel.start("dew_hare", Loadout.starters(db), "body_tempering", false)
	var p: CombatActor = duel.state.player
	p.last_element = "fire"
	p.resonance = 2
	var chain: Array[String] = CombatInfo.chain(p, db)
	assert_eq(chain.size(), 4)
	assert_eq(chain[1], "fire")
	assert_eq(chain[2], CombatInfo.next_link(p))
	assert_eq(str(CombatMath.GENERATES[chain[0]]), "fire")
	assert_eq(CombatInfo.intent_kind({"targeting": "area"}), "area")
	assert_false(CombatInfo.harms(CombatInfo.intent_kind({"effects": [{"kind": "heal"}]})))
	p.cooldowns["basic_strike"] = 5
	assert_eq(CombatInfo.cast_block(duel, "basic_strike"), "ui.tech_cooling")


func test_trial_window_matches_the_sim() -> void:
	for early: int in [0, 1]:
		var trial: TribulationSim = TribulationSim.new(SimRng.new(1), db)
		trial.start("body_tempering", {"dao_heart": 50.0})
		trial.state.telegraph_left = trial.state.window + early
		assert_eq(TrialInfo.in_window(trial.state), early == 0)
		for lane: int in trial.state.struck_lanes:
			trial.apply_command("guard_lane", {"lane": lane})
		while trial.state.wave_index == 0:
			trial.tick()
		assert_eq(trial.state.last_wave_ok, early == 0)


func test_event_info() -> void:
	var shown: int = 0
	for id: String in db.events:
		var lines: Dictionary = load(str(db.events[id]["file"])).get("lines")
		for key: String in lines:
			if str(lines[key].get("type", "")) == "response":
				shown += EventInfo.ahead(lines, str(lines[key]["next_id"]) + "|").size()
	assert_gt(shown, 100)
	var api: EventAPI = EventAPI.new(s, db)
	var before: Dictionary = EventInfo.snapshot(s)
	api.add_karma(-2.0)
	var moved: Array[Dictionary] = EventInfo.changes(before, api)
	assert_eq(moved.size(), 1)
	assert_false(EventInfo.good(moved[0]))


func test_realm_info() -> void:
	assert_eq(RealmInfo.best_tier(s), 1)
	assert_false(RealmInfo.tier_open(s, 2))
	s.realm_tier_cleared = 3
	assert_eq(RealmInfo.best_tier(s), 3)
	for id: String in db.relics:
		var deltas: Dictionary = RealmInfo.relic(db, id)
		assert_false(deltas.is_empty(), id)
	assert_true(RealmInfo.good("cooldown", -0.1))
	assert_false(RealmInfo.good("atk", -0.1))


func test_every_look_resolves() -> void:
	for id: String in db.enemies:
		assert_true(Look.data()["beasts"].has(id), id)
	var icons: Array[String] = []
	for table: Dictionary in [db.items, db.techniques, db.artifacts]:
		for id: String in table:
			icons.append(Look.icon(id))
			assert_has(Tokens.tiers(), Look.tier(id), id)
	for table: String in ["beasts", "nodes", "intents", "status", "goals", "mandates", "dao"]:
		for value: Variant in (Look.data()[table] as Dictionary).values():
			if value is String:
				icons.append(value)
	for icon: String in icons:
		assert_true(ResourceLoader.exists("res://assets/ui/icons/%s.svg" % icon), icon)


func test_cave_and_boss_art() -> void:
	for id: String in db.cave_buildings:
		var look: Array = Look.of("cave", id, [])
		assert_true(ResourceLoader.exists("res://assets/ui/scene/%s.png" % look[0]), id)
		assert_true(ResourceLoader.exists("res://assets/ui/icons/%s.svg" % look[1]), id)
	assert_true(ResourceLoader.exists("res://assets/ui/scene/cave_plot.png"))
	for id: String in db.enemies:
		if CombatInfo.is_boss(db, id):
			assert_ne(Look.beast(id), "b_king", id)


func test_crest_info() -> void:
	assert_eq(CrestInfo.weakness(db, "dew_hare"), "metal")
	assert_gt(float(CrestInfo.foe_stats(db, "dew_hare")["hp"]), 0.0)
	var by: Dictionary = {}
	for id: String in db.techniques:
		by[CombatInfo.element(db, id)] = id
	var two: Array[String] = [by["fire"], by["wood"]]
	assert_eq(CrestInfo.elements(db, two), ["wood", "fire"] as Array[String])
	assert_eq(CrestInfo.best_chain(db, two), 1)
	assert_eq(CrestInfo.best_chain(db, [by["wood"], by["earth"]] as Array[String]), 0)
	var all: Array[String] = []
	all.assign(by.values())
	assert_eq(CrestInfo.best_chain(db, all), db.combat_int("resonance_max_stacks", 4))
	assert_gte(CrestInfo.titles_earned(s, db), 1)
	assert_false(bool(s.achievements.get(CrestInfo.next_feat(s, db), false)))
	var before: float = CrestInfo.carried(s, db)
	LootRoll.grant(s, "heal_pill", 2.0)
	assert_eq(CrestInfo.carried(s, db), before + 2.0)
	s.realm_id = "foundation"
	SectFlow.join(s, db, "azure_sword")
	s.contribution = 0.0
	assert_ne(CrestInfo.lesson(s, db), "")
	s.contribution = 5000.0
	assert_eq(CrestInfo.lesson(s, db), Claims.learnable(s, db)[0])
	assert_eq(CrestInfo.puppet_state(s, db), "rest")
	s.realm_id = "nascent_soul"
	s.lifespan_years = 2000.0
	SpiritPuppet.configure(s, db, {"order": "hunt", "region": "misty_woods"})
	assert_eq(CrestInfo.puppet_state(s, db), "work")
	s.age_years = 1990.0
	assert_eq(CrestInfo.puppet_state(s, db), "spent")
	assert_lte(CrestInfo.realm_floors(db).x, CrestInfo.realm_floors(db).y)
	s.realm_run = {"cleared": true, "floors": 9, "index": 8}
	assert_eq(CrestInfo.floors_done(s), 9)
