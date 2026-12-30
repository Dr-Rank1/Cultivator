extends GutTest

var db: ContentDB
var clock: ManualClock


func before_all() -> void:
	db = ContentDB.new()
	db.load_from_dir()


func _sim(realm_id: String = "body_tempering") -> GameSim:
	clock = ManualClock.new()
	var sim: GameSim = GameSim.new(SimRng.new(3), clock, db)
	sim.prepare_new_life()
	sim.state.root_tier = "mixed"
	sim.apply_command(SimCommand.new("set_name", {"name": "Lin"}))
	sim.apply_command(SimCommand.new("choose_origin", {"origin_id": "orphan"}))
	sim.apply_command(SimCommand.new("begin_life"))
	sim.state.realm_id = realm_id
	return sim


func _do(sim: GameSim, kind: String, id: String = "", step: int = 0) -> SimResult:
	return sim.apply_command(SimCommand.new(kind, {"id": id, "step": step}))


func _goal(sim: GameSim) -> String:
	return str(NextGoal.pick(sim.state, db)["kind"])


func test_rewards_respect_contracts() -> void:
	var catalog: I18nCatalog = I18nCatalog.new()
	catalog.load_csv()
	var errors: Array[String] = HonorsValidator.new().validate(db, catalog.keys)
	assert_eq(errors.size(), 0, str(errors))
	var other: ContentDB = ContentDB.new()
	other.load_from_dir()
	other.honors["gifts"][0]["items"] = {"core_pill": 1, "stones": 900}
	errors = HonorsValidator.new().validate(other, catalog.keys)
	assert_true(errors.has("reward holds core_pill"))
	assert_eq(errors.size(), 2, str(errors))


func test_gift_opens_once_per_save() -> void:
	var sim: GameSim = _sim()
	assert_false(_do(sim, "gift_claim", "body_tempering").ok)
	sim.state.stage_index = 3
	var before: float = sim.state.stones
	var result: SimResult = _do(sim, "gift_claim", "body_tempering")
	assert_true(result.ok)
	assert_gt(sim.state.stones, before)
	assert_false(_do(sim, "gift_claim", "body_tempering").ok)
	sim.state.dead = true
	sim.apply_command(SimCommand.new("karmic_return"))
	assert_eq(Honors.gift_status(sim.state, db, Honors.gifts(db)[0]), "claimed")


func test_mandate_marks_survive_missed_days() -> void:
	var sim: GameSim = _sim()
	for day: int in 3:
		sim.apply_command(SimCommand.new("mandate_refresh"))
		for id: String in sim.state.mandates["ids"]:
			Mandates.note(sim.state, str(db.mandates[id]["kind"]), 1e9)
		assert_true(_do(sim, "claim_all", "mandates").ok)
		clock.advance(86400.0 * 5)
	assert_eq(Honors.chest_marks(sim.state), 9)
	assert_true(_do(sim, "chest_claim").ok)
	assert_eq(Honors.chest_marks(sim.state), 0)
	assert_false(_do(sim, "chest_claim").ok)


func test_codex_remembers_and_pays_once() -> void:
	var sim: GameSim = _sim()
	var herbs: Array = Codex.entries(db, "herbs")
	for i: int in herbs.size() / 2 + 1:
		LootRoll.grant(sim.state, str(herbs[i]), 1.0)
	sim.apply_command(SimCommand.new("noop"))
	sim.state.inventory.clear()
	assert_true(Codex.found(sim.state, "herbs", str(herbs[0])))
	assert_true(_do(sim, "codex_claim", "herbs", 25).ok)
	assert_false(_do(sim, "codex_claim", "herbs", 25).ok)
	assert_false(_do(sim, "codex_claim", "herbs", 100).ok)
	assert_false(_do(sim, "codex_claim", "herbs", 30).ok)
	assert_eq(Codex.status(sim.state, db, "herbs", 50), "ready")


func test_rankings_climb_and_report() -> void:
	var sim: GameSim = _sim()
	var board: Array[Dictionary] = Rankings.board(sim.state, db)
	assert_eq(board.size(), 100)
	var start: int = Rankings.rank(sim.state, db)
	assert_true(bool(board[start - 1].get("player", false)))
	assert_true(bool(Rankings.ladder(db)[3]["rival"]))
	for i: int in 99:
		assert_gte(float(board[i]["power"]), float(board[i + 1]["power"]))
	sim.events.drain()
	sim.state.qi = sim.stage_cost()
	sim.apply_command(SimCommand.new("breakthrough"))
	var climbed: bool = false
	for event: SimEvent in sim.events.drain():
		climbed = climbed or event.kind == "rank_up"
	assert_true(climbed)
	assert_lt(Rankings.rank(sim.state, db), start)


func test_titles_need_their_achievement() -> void:
	var sim: GameSim = _sim()
	assert_eq(str(Honors.worn(sim.state, db)["id"]), "novice")
	assert_eq(_do(sim, "title_set", "slayer").error_key, "error.title_locked")
	sim.state.achievements["boss_kill"] = true
	assert_true(_do(sim, "title_set", "slayer").ok)
	assert_eq(str(Honors.worn(sim.state, db)["id"]), "slayer")


func test_every_dot_can_be_claimed() -> void:
	var sim: GameSim = _sim()
	assert_eq(Claims.dots(sim.state, db).size(), 0)
	sim.state.realm_id = "foundation"
	sim.state.cave_ranks["herb_garden"] = 2
	LootRoll.grant(sim.state, "herbs", 5.0)
	CaveFlow.plant_plot(sim.state, db, 0)
	CaveFlow.plant_plot(sim.state, db, 1)
	CaveFlow.tick(sim.state, db, 99999.0)
	for id: String in db.enemies:
		sim.state.bestiary[id] = true
	SectFlow.join(sim.state, db, str(db.sects.keys()[0]))
	for id: String in db.sect_missions:
		if str(db.sect_missions[id]["kind"]) == "escort":
			sim.state.sect_mission = id
	sim.state.contribution = 500.0
	SectFlow.tick(sim.state, db, 1.0)
	var dots: Dictionary = Claims.dots(sim.state, db)
	assert_eq(int(dots["cave"]), 2)
	assert_gt(int(dots["learn"]), 0)
	var seen: Dictionary = {}
	for row: Dictionary in Claims.open(sim.state, db):
		assert_false(seen.has(str(row)))
		seen[str(row)] = true
	assert_true(_do(sim, "claim_all").ok)
	assert_eq(sim.state.contribution >= 500.0, true)
	for tech_id: String in Claims.learnable(sim.state, db):
		assert_true(SectFlow.learn(sim.state, db, tech_id).ok)
	assert_eq(Claims.dots(sim.state, db).size(), 0, str(Claims.dots(sim.state, db)))
	sim.state.qi = sim.stage_cost()
	assert_eq(int(Claims.dots(sim.state, db)["cultivate"]), 1)


func test_gear_advice_picks_the_best() -> void:
	var sim: GameSim = _sim()
	var weak: String = ArtifactFlow.grant(sim.state, db, "reed_sword", null)
	var strong: String = ArtifactFlow.grant(sim.state, db, "iron_saber", null)
	ArtifactFlow.equip(sim.state, db, weak)
	var change: Dictionary = GearAdvice.delta(sim.state, db, ArtifactFlow.find(sim.state, strong))
	assert_gt(float(change["atk"]), 0.0)
	assert_true(_do(sim, "equip_best").ok)
	assert_eq(str(sim.state.equipped["weapon"]), strong)
	assert_false(_do(sim, "equip_best").ok)


func test_next_goal_order() -> void:
	var sim: GameSim = _sim()
	assert_eq(_goal(sim), "explore")
	sim.state.region_progress["misty_woods"] = 1
	assert_eq(_goal(sim), "hunt")
	ArtifactFlow.grant(sim.state, db, "reed_sword", null)
	assert_eq(_goal(sim), "equip")
	sim.state.injured = true
	LootRoll.grant(sim.state, "heal_pill", 1.0)
	assert_eq(_goal(sim), "heal")
	sim.state.stage_index = 3
	assert_eq(_goal(sim), "claim")
	sim.state.qi = sim.stage_cost()
	assert_eq(_goal(sim), "breakthrough")
	sim.state.stage_index = db.stage_count("body_tempering")
	sim.state.qi = sim.stage_cost()
	assert_eq(_goal(sim), "tribulation")
	sim.state.dead = true
	assert_eq(_goal(sim), "rebirth")


func test_next_goal_guides_to_every_gate_pill() -> void:
	for realm_id: String in db.honors["gates"]:
		var sim: GameSim = _sim(realm_id)
		sim.state.inventory.clear()
		sim.state.insight = 0.0
		sim.state.stage_index = db.stage_count(realm_id)
		sim.state.qi = sim.stage_cost()
		var recipe: Dictionary = db.recipes[db.honors["gates"][realm_id]]
		for item_id: String in recipe["cost"]:
			assert_eq(_goal(sim), "seek", item_id)
			LootRoll.grant(sim.state, item_id, float(recipe["cost"][item_id]))
		assert_eq(_goal(sim), "brew")
		AlchemyFlow.start_brew(sim.state, db, str(recipe["id"]))
		assert_eq(_goal(sim), "brewing")


func test_welcome_report_lists_changes() -> void:
	var sim: GameSim = _sim()
	sim.state.wander_on = true
	sim.state.cave_queue.append({"id": "forge", "rank": 1, "left_s": 10.0})
	sim.events.drain()
	clock.advance(3600.0)
	sim.apply_offline()
	var report: Dictionary = sim.events.drain()[-1].payload
	assert_true(bool(report["show"]))
	assert_gt(float(report["qi"]), 0.0)
	assert_gt(float(report["items"]["herbs"]), 0.0)
	assert_eq((report["built"] as Array).size(), 1)


func test_save_v7_migration_and_fixture() -> void:
	var codec: SaveCodec = SaveCodec.new()
	var old: GameState = codec.decode(
		FileAccess.get_file_as_string("res://tests/fixtures/save_v6.json")
	)
	assert_eq(old.save_version, 7)
	assert_eq(Honors.chest_marks(old), 0)
	var moved: Dictionary = codec.migrate(
		{"save_version": 6, "mandates": {"claimed": {"a": true, "b": true}}}
	)
	assert_eq(int(moved["honors"]["marks"]), 2)
	var now: GameState = codec.decode(
		FileAccess.get_file_as_string("res://tests/fixtures/save_v7.json")
	)
	assert_eq(Honors.chest_marks(now), 4)
	assert_true(Codex.found(now, "artifacts", "reed_sword"))
	var again: GameState = codec.decode(codec.encode(now))
	assert_eq(str(Honors.worn(again, db)["id"]), "hunter")
