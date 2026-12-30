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


func test_region_two_locked_until_qi() -> void:
	var sim: GameSim = _sim()
	var content: ContentDB = _content()
	assert_true(WorldMath.region_unlocked(sim.state, content, "misty_woods"))
	assert_false(WorldMath.region_unlocked(sim.state, content, "azure_peaks"))
	sim.state.realm_id = "qi_condensation"
	assert_true(WorldMath.region_unlocked(sim.state, content, "azure_peaks"))


func test_gather_grants_loot_and_cooldown() -> void:
	var sim: GameSim = _sim()
	var herbs_before: float = sim.state.herbs
	var result: SimResult = sim.apply_command(
		SimCommand.new("explore_node", {"node_id": "woods_herbs"})
	)
	assert_true(result.ok)
	assert_gt(sim.state.herbs, herbs_before)
	assert_eq(
		sim.apply_command(SimCommand.new("explore_node", {"node_id": "woods_herbs"})).error_key,
		"ui.node_cooldown"
	)


func test_hunt_sets_pending_fight() -> void:
	var sim: GameSim = _sim()
	var result: SimResult = sim.apply_command(
		SimCommand.new("explore_node", {"node_id": "woods_hare"})
	)
	assert_true(result.ok)
	assert_eq(str(result.data.get("action", "")), "fight")
	assert_eq(sim.state.pending_fight, "dew_hare")


func test_bestiary_on_first_kill() -> void:
	var sim: GameSim = _sim()
	sim.apply_command(SimCommand.new("explore_node", {"node_id": "woods_hare"}))
	sim.apply_command(SimCommand.new("finish_fight", {"victory": true}))
	assert_true(bool(sim.state.bestiary.get("dew_hare", false)))


func test_wander_skips_events_and_still_gathers() -> void:
	var sim: GameSim = _sim()
	sim.apply_command(SimCommand.new("set_wander", {"enabled": true}))
	var herbs_before: float = ItemBag.count(sim.state, "herbs")
	var stones_before: float = sim.state.stones
	sim.advance(64.0)
	var gained: bool = (
		ItemBag.count(sim.state, "herbs") > herbs_before or sim.state.stones > stones_before
	)
	assert_true(gained)


func test_wander_respects_lifespan() -> void:
	var sim: GameSim = _sim()
	sim.state.age_years = sim.state.lifespan_years - 0.005
	sim.apply_command(SimCommand.new("set_wander", {"enabled": true}))
	sim.advance(16.0)
	assert_eq(sim.state.herbs, 0.0)


func test_event_preconditions_and_flags() -> void:
	var sim: GameSim = _sim()
	var content: ContentDB = _content()
	var event: Dictionary = content.events["mei_herbs"]
	assert_true(EventPreconditions.eligible(sim.state, content, event))
	sim.state.flags["mei_herbs_done"] = true
	assert_false(EventPreconditions.eligible(sim.state, content, event))
	var peaks: Dictionary = content.events["shen_peaks"]
	assert_false(EventPreconditions.eligible(sim.state, content, peaks))
	sim.state.realm_id = "qi_condensation"
	sim.state.flags["shen_met"] = true
	assert_true(EventPreconditions.eligible(sim.state, content, peaks))


func test_event_api_whitelist_and_karma_clamp() -> void:
	var sim: GameSim = _sim()
	var api: EventAPI = EventAPI.new(sim.state, _content())
	api.add_karma(500.0)
	assert_eq(sim.state.karma, 100.0)
	api.give_item("herbs", 3.0)
	assert_eq(sim.state.herbs, 3.0)
	api.set_flag("met_mei")
	assert_true(api.has_flag("met_mei"))
	api.teach_technique("reed_bind")
	assert_true(sim.state.known_techniques.has("reed_bind"))
	assert_false(EventAPI.METHODS.has("queue_free"))


func test_save_defaults_keep_old_lives() -> void:
	var loaded: GameState = GameState.from_dict({"save_version": 1, "qi": 4.0})
	assert_eq(loaded.qi, 4.0)
	assert_false(loaded.wander_on)
	assert_true(loaded.known_techniques.has("basic_strike"))
	assert_true(loaded.flags.is_empty())


func test_wander_matches_a_full_scan() -> void:
	var sim: GameSim = _sim()
	var content: ContentDB = _content()
	sim.state.realm_id = "core_formation"
	var rng: SimRng = SimRng.new(7)
	for _i: int in 40:
		var best: String = ""
		var top: int = -1
		for region_id: String in content.region_order:
			for raw: Variant in content.region(region_id)["nodes"]:
				var kind: String = str(content.nodes[str(raw)]["kind"])
				var rank: int = int(content.world_float("priority_%s" % kind, 0.0))
				if kind in ["event", "boss"] or rank <= top:
					continue
				if WorldMath.block_key(sim.state, content, str(raw)) == "":
					top = rank
					best = str(raw)
		assert_eq(WanderPolicy.next_node(sim.state, content), best)
		for node_id: String in content.nodes.keys():
			if rng.randf() < 0.2:
				sim.state.node_ready_at[node_id] = 100.0
			elif rng.randf() < 0.1:
				sim.state.node_ready_at.erase(node_id)


func test_event_lookup_matches_a_full_scan() -> void:
	var sim: GameSim = _sim()
	var content: ContentDB = _content()
	sim.state.realm_id = "nascent_soul"
	for pass_index: int in 2:
		for region_id: String in content.region_order:
			var found: bool = false
			for event_id: String in content.event_order:
				var event: Dictionary = content.events[event_id]
				if str(event.get("region_id", "")) == region_id:
					found = found or EventPreconditions.eligible(sim.state, content, event)
			assert_eq(EventPreconditions.any_for_region(sim.state, content, region_id), found)
			var pick: Dictionary = EventPreconditions.pick_for_region(sim.state, content, region_id)
			assert_eq(not pick.is_empty(), found, "%s %d" % [region_id, pass_index])
		for event_id: String in content.event_order:
			sim.state.completed_events[event_id] = true
