extends GutTest

var db: ContentDB


func before_all() -> void:
	db = ContentDB.new()
	db.load_from_dir()


func _sim(realm_id: String = "body_tempering", origin: String = "orphan") -> GameSim:
	var sim: GameSim = GameSim.new(SimRng.new(3), ManualClock.new(), db)
	sim.prepare_new_life()
	sim.state.root_tier = "mixed"
	sim.state.root_primary = "wood"
	sim.apply_command(SimCommand.new("set_name", {"name": "Lin"}))
	sim.apply_command(SimCommand.new("choose_origin", {"origin_id": origin}))
	sim.apply_command(SimCommand.new("begin_life"))
	sim.state.realm_id = realm_id
	return sim


func _win(sim: GameSim, node_id: String) -> SimResult:
	sim.state.node_ready_at.clear()
	assert_true(sim.apply_command(SimCommand.new("explore_node", {"node_id": node_id})).ok)
	return sim.apply_command(SimCommand.new("finish_fight", {"victory": true}))


func test_validator_flags_unreachable_content() -> void:
	var other: ContentDB = ContentDB.new()
	other.load_from_dir()
	var catalog: I18nCatalog = I18nCatalog.new()
	catalog.load_csv()
	assert_eq(ReachValidator.new().validate(other, catalog.keys).size(), 0)
	other.drops["secret"] = {}
	var errors: Array[String] = ReachValidator.new().validate(other, catalog.keys)
	assert_true(errors.has("item star_sand is unreachable"))


func test_hunt_rotates_enemies_and_teaches() -> void:
	var sim: GameSim = _sim()
	var pool: Array[String] = WorldDrops.pool(db, "woods_hare")
	assert_eq(pool.size(), 3)
	for enemy_id: String in pool:
		assert_eq(WorldDrops.next_enemy(sim.state, db, "woods_hare"), enemy_id)
		_win(sim, "woods_hare")
		assert_true(bool(sim.state.bestiary.get(enemy_id, false)))
	assert_eq(WorldDrops.next_enemy(sim.state, db, "woods_hare"), pool[0])
	assert_true(Loadout.known(sim.state, db).has("reed_bind"))


func test_boss_drops_an_artifact_and_reports_it() -> void:
	var sim: GameSim = _sim()
	var result: SimResult = _win(sim, "woods_boss")
	assert_gte(sim.state.owned_artifacts.size(), 1)
	var kinds: Array[String] = []
	for row: Dictionary in result.data["bonus"]:
		kinds.append(str(row["kind"]))
	assert_true(kinds.has("artifact"))


func test_cache_always_adds_a_material() -> void:
	var sim: GameSim = _sim()
	var result: SimResult = sim.apply_command(
		SimCommand.new("explore_node", {"node_id": "woods_cache"})
	)
	assert_gte((result.data["bonus"] as Array).size(), 2)


func test_loadout_respects_realm_slots() -> void:
	var sim: GameSim = _sim()
	assert_eq(Loadout.active(sim.state, db).size(), 4)
	assert_true(Loadout.learn(sim.state, db, "reed_bind"))
	assert_false(Loadout.learn(sim.state, db, "reed_bind"))
	Loadout.toggle(sim.state, db, Loadout.active(sim.state, db)[0])
	assert_eq(Loadout.active(sim.state, db).size(), 3)
	for tech_id: String in Loadout.known(sim.state, db):
		if not Loadout.active(sim.state, db).has(tech_id):
			Loadout.toggle(sim.state, db, tech_id)
	assert_eq(Loadout.active(sim.state, db).size(), 4)
	for tech_id: String in Loadout.active(sim.state, db):
		Loadout.toggle(sim.state, db, tech_id)
	assert_eq(Loadout.active(sim.state, db).size(), 1)
	assert_eq(Loadout.toggle(sim.state, db, sim.state.loadout[0]).error_key, "error.loadout_last")
	assert_true(sim.apply_command(SimCommand.new("auto_loadout")).ok)
	sim.state.realm_id = "qi_condensation"
	Loadout.grant_realm(sim.state, db)
	assert_eq(Loadout.active(sim.state, db).size(), 5)


func test_disciple_starts_with_an_element_technique() -> void:
	var sim: GameSim = _sim("body_tempering", "sect_disciple")
	assert_true(Loadout.known(sim.state, db).has("reed_bind"))


func test_player_hp_scales_and_self_effects_help_caster() -> void:
	var combat: CombatSim = CombatSim.new(SimRng.new(1), db)
	combat.start("jade_koi", Loadout.starters(db), "core_formation")
	var base: float = db.combat_float("player_hp", 0.0)
	assert_almost_eq(combat.state.player.max_hp, base * combat.state.player.realm_stat, 0.01)
	ItemMods.apply_combat(combat, GameState.new(), db)
	assert_gt(combat.state.player.max_hp, base * 2.0)
	var player: CombatActor = combat.state.player
	player.hp = player.max_hp * 0.5
	CombatHit.apply_effects(
		combat.state,
		db,
		combat.state.enemy,
		[{"kind": "heal", "frac": 0.1}, {"kind": "shield", "frac": 5.0}]
	)
	assert_almost_eq(player.hp, player.max_hp * 0.6, 0.01)
	assert_almost_eq(player.shield, player.max_hp * 0.5, 0.01)
	assert_eq(combat.state.enemy.shield, 0.0)


func test_every_origin_has_its_own_encounter() -> void:
	var sim: GameSim = _sim()
	for origin_id: String in db.origins.keys():
		var found: int = 0
		sim.state.origin_id = origin_id
		sim.state.realm_id = "nascent_soul"
		for event_id: String in db.event_order:
			var event: Dictionary = db.events[event_id]
			if str(event.get("origin", "")) == "":
				continue
			var ok: bool = EventPreconditions.eligible(sim.state, db, event)
			assert_eq(ok, str(event["origin"]) == origin_id, event_id)
			found += 1 if ok else 0
		assert_eq(found, 1, origin_id)


func test_seen_repeatable_event_yields_to_fresh_ones() -> void:
	var sim: GameSim = _sim("nascent_soul")
	var event: Dictionary = db.events["shen_return"]
	for flag: Variant in event["flags_all"]:
		sim.state.flags[str(flag)] = true
	var region_id: String = str(event["region_id"])
	for event_id: String in db.event_order:
		sim.state.completed_events[event_id] = true
		if event_id == "shen_return":
			break
	var next: Dictionary = EventPreconditions.pick_for_region(sim.state, db, region_id)
	assert_ne(str(next.get("id", "shen_return")), "shen_return")
	for event_id: String in db.event_order:
		sim.state.completed_events[event_id] = true
	next = EventPreconditions.pick_for_region(sim.state, db, region_id)
	assert_eq(str(next.get("id", "")), "shen_return")


func test_puppet_follows_orders_and_keeps_reserve() -> void:
	var sim: GameSim = _sim()
	var order: SimCommand = SimCommand.new("set_puppet", {"order": "hunt", "reserve": 50})
	assert_eq(sim.apply_command(order).error_key, "error.puppet_locked")
	sim.state.realm_id = "nascent_soul"
	sim.state.lifespan_years = sim.state.age_years + 50.1
	assert_true(sim.apply_command(order).ok)
	SpiritPuppet.run_offline(sim.state, db, SimRng.new(1), 3000.0)
	var done: int = SpiritPuppet.report(sim.state)
	assert_between(done, 4, 5)
	assert_gte(WorldMath.remaining_years(sim.state), 50.0)
	assert_gt(sim.state.bestiary.size(), 0)
	SpiritPuppet.clear_report(sim.state)
	assert_eq(SpiritPuppet.report(sim.state), 0)


func test_realm_seed_replay_leave_and_bonus() -> void:
	var sim: GameSim = _sim("core_formation")
	assert_true(sim.apply_command(SimCommand.new("realm_start", {"tier": 1})).ok)
	var run_seed: int = int(sim.state.realm_run["seed"])
	assert_between(run_seed, 1, 999999)
	var print_a: String = RealmGraph.fingerprint(sim.state.realm_run)
	sim.apply_command(SimCommand.new("realm_abandon"))
	sim.apply_command(SimCommand.new("realm_close"))
	sim.apply_command(SimCommand.new("realm_start", {"tier": 1, "seed": run_seed}))
	assert_eq(RealmGraph.fingerprint(sim.state.realm_run), print_a)
	RealmNodes.current(sim.state)["kind"] = "merchant"
	assert_false(RealmNodes.can_buy(sim.state, db))
	assert_true(sim.apply_command(SimCommand.new("realm_leave")).ok)
	assert_true(bool(RealmNodes.current(sim.state)["done"]))
	sim.state.realm_run["phase"] = "summary"
	sim.state.realm_run["cleared"] = true
	RealmFlow.settle(sim.state, db)
	assert_eq((sim.state.realm_run["bonus"] as Array).size(), 2)


func test_save_v6_keeps_loadout_and_journey() -> void:
	var codec: SaveCodec = SaveCodec.new()
	var old: GameState = codec.decode(
		FileAccess.get_file_as_string("res://tests/fixtures/save_v5.json")
	)
	assert_eq(old.bag_capacity, 160)
	assert_true(old.loadout.is_empty())
	var now: GameState = codec.decode(
		FileAccess.get_file_as_string("res://tests/fixtures/save_v6.json")
	)
	assert_eq(now.save_version, 7)
	assert_eq(now.loadout[0], "mist_needle")
	assert_eq(int(now.journey["seek"]), 3)
	var again: GameState = codec.decode(codec.encode(now))
	assert_eq(again.loadout, now.loadout)
	assert_eq(WorldDrops.next_enemy(again, db, "woods_hare"), WorldDrops.pool(db, "woods_hare")[2])


func test_every_literal_text_key_exists() -> void:
	var catalog: I18nCatalog = I18nCatalog.new()
	catalog.load_csv()
	var pattern: RegEx = RegEx.create_from_string('"((?:ui|error|use|fx|src|puppet)\\.[a-z_]+)"')
	var keys: Array[String] = []
	for folder: String in [
		"res://ui/",
		"res://sim/",
		"res://sim/items/",
		"res://sim/world/",
		"res://sim/combat/",
		"res://sim/meta/",
	]:
		for file: String in DirAccess.get_files_at(folder):
			if not file.ends_with(".gd"):
				continue
			for hit: RegExMatch in pattern.search_all(FileAccess.get_file_as_string(folder + file)):
				keys.append(hit.get_string(1))
	for item_id: String in db.items.keys():
		var item: Dictionary = db.items[item_id]
		var use: String = str(item.get("use", "none"))
		keys.append(
			"use.buff_atk" if use == "atk" and str(item["kind"]) != "pill" else "use." + use
		)
	var missing: Array[String] = catalog.missing_from(keys)
	assert_eq(missing.size(), 0, str(missing))
