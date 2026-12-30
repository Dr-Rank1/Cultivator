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


func _duel(state: GameState, content: ContentDB, seed_value: int) -> CombatSim:
	var combat: CombatSim = CombatSim.new(SimRng.new(seed_value), content)
	combat.start(state.pending_fight, Loadout.active(state, content), state.realm_id)
	ItemMods.apply_combat(combat, state, content)
	RealmCombat.apply(combat, state, content)
	return combat


func _fighting(content: ContentDB) -> GameState:
	var state: GameState = _state(content)
	RealmFlow.start(state, content, 1, 7)
	state.realm_run["nodes"][0] = {"kind": "boss", "enemy_id": "jade_abyss_warden", "done": false}
	RealmFlow.enter(state, content)
	return state


func _reload(state: GameState) -> GameState:
	var codec: SaveCodec = SaveCodec.new()
	return codec.decode(codec.encode(state))


func test_kept_duel_resumes_mid_fight() -> void:
	var content: ContentDB = _content()
	var state: GameState = _fighting(content)
	var first: CombatSim = _duel(state, content, 5)
	for _i: int in 45:
		CombatPolicy.act(first, "manual_optimal")
		first.tick()
	first.apply_command("guard_on")
	RealmCombat.keep(first, state, false)
	var loaded: GameState = _reload(state)
	var again: CombatSim = _duel(loaded, content, 99)
	assert_false(RealmCombat.resume(again, loaded, content))
	assert_eq(again.state.tick, 45)
	assert_eq(again.state.intent_id, first.state.intent_id)
	assert_eq(again.state.telegraph_left, first.state.telegraph_left)
	assert_almost_eq(again.state.enemy.hp, first.state.enemy.hp, 0.001)
	assert_almost_eq(again.state.player.hp, first.state.player.hp, 0.001)
	assert_eq(again.state.player.cooldowns, first.state.player.cooldowns)
	assert_eq(again.state.rng_state, first.state.rng_state)
	assert_false(again.state.player.guarding)
	first.apply_command("guard_off")
	for _i: int in 60:
		CombatPolicy.act(first, "manual_optimal")
		CombatPolicy.act(again, "manual_optimal")
		first.tick()
		again.tick()
	assert_eq(again.state.intent_id, first.state.intent_id)
	assert_almost_eq(again.state.player.hp, first.state.player.hp, 0.01)


func test_kept_duel_does_not_stack_auto_boost() -> void:
	var content: ContentDB = _content()
	var state: GameState = _fighting(content)
	var first: CombatSim = _duel(state, content, 5)
	var atk: float = first.state.player.atk
	first.tune().auto_boost = 1.5
	first.tune().set_auto(first.state.player, true)
	first.tick()
	RealmCombat.keep(first, state, true)
	var again: CombatSim = _duel(state, content, 6)
	assert_true(RealmCombat.resume(again, state, content))
	assert_almost_eq(again.state.player.atk, atk, 0.0001)


func test_kept_duel_is_dropped_when_stale_or_over() -> void:
	var content: ContentDB = _content()
	var state: GameState = _fighting(content)
	var first: CombatSim = _duel(state, content, 5)
	first.tick()
	first.state.outcome = "defeat"
	RealmCombat.keep(first, state, false)
	var again: CombatSim = _duel(state, content, 6)
	RealmCombat.resume(again, state, content)
	assert_eq(again.state.outcome, "defeat")
	(state.realm_run["duel"] as Dictionary)["intent_id"] = "gone"
	var fresh: CombatSim = _duel(state, content, 6)
	RealmCombat.resume(fresh, state, content)
	assert_eq(fresh.state.tick, 0)
	RealmFlow.on_fight_end(state, content, SimRng.new(1), true)
	assert_false(state.realm_run.has("duel"))
	RealmCombat.keep(first, state, false)
	assert_false(state.realm_run.has("duel"))


func test_bot_carries_the_realm_loadout() -> void:
	var content: ContentDB = _content()
	var carried: Array[String] = Loadout.active(RealmBot._core_life(content, 1), content)
	assert_has(carried, "cloud_slash")
	assert_has(carried, "jade_tide")
