extends GutTest


func _content() -> ContentDB:
	var content: ContentDB = ContentDB.new()
	content.load_from_dir()
	return content


func _prep(content: ContentDB) -> Dictionary:
	return {
		"dao_heart": content.trib_float("dao_heart_start", 50.0),
		"karma": 0.0,
		"use_pill": false,
		"use_talisman": false,
		"use_artifact": false,
		"timing_assist": false,
	}


func _sim(realm_id: String, seed_value: int = 1) -> TribulationSim:
	var content: ContentDB = _content()
	var sim: TribulationSim = TribulationSim.new(SimRng.new(seed_value), content)
	sim.start(realm_id, _prep(content))
	return sim


func _guard_wave(sim: TribulationSim) -> void:
	while sim.state.act == 1 and sim.state.outcome == "ongoing":
		if sim.state.telegraph_left > 0 and sim.state.telegraph_left <= sim.state.window:
			for lane: int in sim.state.struck_lanes:
				sim.apply_command("guard_lane", {"lane": lane})
		sim.tick()
		if sim.state.wave_index > 0 and sim.state.telegraph_left == sim.state.telegraph_max:
			break
		if sim.state.act != 1 or sim.state.outcome != "ongoing":
			break


func test_heart_check_clamps() -> void:
	var content: ContentDB = _content()
	assert_almost_eq(TribulationMath.heart_chance(50.0, 0.0, 0.0, content), 0.85, 0.0001)
	assert_almost_eq(TribulationMath.heart_chance(0.0, -100.0, 0.0, content), 0.15, 0.0001)
	assert_almost_eq(TribulationMath.heart_chance(90.0, 100.0, 0.2, content), 0.90, 0.0001)


func test_correct_guard_clears_a_wave() -> void:
	var sim: TribulationSim = _sim("body_tempering", 3)
	var first_lanes: Array[int] = sim.state.struck_lanes.duplicate()
	_guard_wave(sim)
	assert_true(sim.state.waves_guarded >= 1)
	assert_eq(first_lanes.size() > 0, true)
	assert_almost_eq(sim.state.shield, 1.0, 0.001)


func test_miss_drains_shield() -> void:
	var sim: TribulationSim = _sim("body_tempering", 4)
	while sim.state.outcome == "ongoing" and sim.state.wave_index == 0:
		sim.tick()
	assert_eq(sim.state.waves_guarded, 0)
	assert_true(sim.state.shield < 1.0)


func test_early_guard_expires_before_long_telegraph() -> void:
	var sim: TribulationSim = _sim("body_tempering", 5)
	if sim.state.telegraph_max <= sim.state.window:
		sim.state.telegraph_max = sim.state.window + 4
		sim.state.telegraph_left = sim.state.telegraph_max
	for lane: int in sim.state.struck_lanes:
		sim.apply_command("guard_lane", {"lane": lane})
	while sim.state.wave_index == 0 and sim.state.outcome == "ongoing":
		sim.tick()
	assert_false(sim.state.last_wave_ok)


func test_awakening_rain_is_act_one_only() -> void:
	var sim: TribulationSim = _sim("body_tempering", 7)
	assert_eq(sim.state.acts, 1)
	assert_eq(sim.state.waves_total, 3)
	var guard: int = 0
	while sim.state.outcome == "ongoing" and guard < 200:
		TribulationPolicy.act(sim, "manual_optimal")
		sim.tick()
		guard += 1
	assert_eq(sim.state.act, 1)
	assert_eq(sim.state.outcome, "ascend")
	assert_almost_eq(sim.state.score, 100.0, 0.001)


func test_full_tribulation_has_three_acts() -> void:
	var sim: TribulationSim = _sim("qi_condensation", 8)
	assert_eq(sim.state.acts, 3)
	assert_eq(sim.state.waves_total, 9)
	var guard: int = 0
	while sim.state.act == 1 and sim.state.outcome == "ongoing" and guard < 400:
		TribulationPolicy.act(sim, "manual_optimal")
		sim.tick()
		guard += 1
	assert_eq(sim.state.act, 2)
	assert_eq(sim.state.phase, "heart")


func test_absorb_perfect_good_and_miss() -> void:
	var content: ContentDB = _content()
	assert_eq(TribulationMath.absorb_grade(0, 0, content), "perfect")
	assert_eq(TribulationMath.absorb_grade(2, 0, content), "perfect")
	assert_eq(TribulationMath.absorb_grade(4, 0, content), "good")
	assert_eq(TribulationMath.absorb_grade(8, 0, content), "miss")
	assert_eq(TribulationMath.absorb_grade(2, 2, content), "good")


func test_same_seed_same_tribulation() -> void:
	var a: Dictionary = TribulationRunner.run_one(
		_content(), "body_tempering", "manual_optimal", 42, {}
	)
	var b: Dictionary = TribulationRunner.run_one(
		_content(), "body_tempering", "manual_optimal", 42, {}
	)
	assert_eq(str(a.get("outcome", "")), str(b.get("outcome", "")))
	assert_almost_eq(float(a.get("score", 0.0)), float(b.get("score", 0.0)), 0.0001)
	assert_eq(int(a.get("ticks", 0)), int(b.get("ticks", 0)))


func test_snapshot_resumes_act_two() -> void:
	var content: ContentDB = _content()
	var sim: TribulationSim = TribulationSim.new(SimRng.new(11), content)
	sim.start("qi_condensation", _prep(content))
	var guard: int = 0
	while sim.state.act == 1 and guard < 400:
		TribulationPolicy.act(sim, "manual_optimal")
		sim.tick()
		guard += 1
	assert_eq(sim.state.act, 2)
	TribulationPolicy.act(sim, "manual_optimal")
	var snap: Dictionary = sim.state.to_dict()
	var rng_state: int = sim.state.rng_state
	var resumed: TribulationSim = TribulationSim.new(SimRng.new(1), content)
	resumed.restore(snap)
	assert_eq(resumed.state.act, 2)
	assert_eq(resumed.state.heart_index, sim.state.heart_index)
	assert_eq(resumed.state.rng_state, rng_state)
	while resumed.state.outcome == "ongoing" and guard < 800:
		TribulationPolicy.act(resumed, "manual_optimal")
		resumed.tick()
		guard += 1
	assert_true(resumed.state.outcome != "ongoing")


func test_outcomes_never_clear_the_life() -> void:
	var content: ContentDB = _content()
	var state: GameState = GameState.new()
	state.life_started = true
	state.cultivator_name = "Lin"
	state.realm_id = "body_tempering"
	state.stage_index = 9
	state.qi = 20.0
	state.insight = 10.0
	TribulationResolve.apply(state, content, "failed")
	assert_true(state.life_started)
	assert_eq(state.cultivator_name, "Lin")
	assert_eq(state.realm_id, "body_tempering")
	assert_almost_eq(state.qi, 13.0, 0.001)
	assert_almost_eq(state.insight, 4.0, 0.001)
	assert_eq(state.tribulation_insight, 5)
	TribulationResolve.apply(state, content, "wounded")
	assert_eq(state.stage_index, 8)
	assert_true(state.injured)
	assert_eq(state.tribulation_insight, 10)
	state.stage_index = 9
	TribulationResolve.apply(state, content, "ascend")
	assert_eq(state.realm_id, "qi_condensation")
	assert_eq(state.stage_index, 0)
	assert_false(state.injured)


func test_insight_caps_at_twenty_five() -> void:
	var content: ContentDB = _content()
	var state: GameState = GameState.new()
	state.tribulation_insight = 23
	TribulationResolve.apply(state, content, "failed")
	assert_eq(state.tribulation_insight, 25)


func test_preview_rises_with_insight_and_pill() -> void:
	var content: ContentDB = _content()
	var state: GameState = GameState.new()
	state.dao_heart = 50.0
	var bare: Dictionary = TribulationPrep.preview(state, content, {})
	state.tribulation_insight = 10
	state.foundation_pills = 1
	state.realm_id = "qi_condensation"
	var ready: Dictionary = TribulationPrep.preview(state, content, {"use_pill": true})
	assert_true(float(ready.get("estimate", 0.0)) > float(bare.get("estimate", 0.0)))
	assert_true(float(ready.get("low", 0.0)) < float(ready.get("high", 0.0)))


func test_full_tribulation_balance_bands() -> void:
	var content: ContentDB = _content()
	var prepared: Dictionary = {"use_pill": true, "use_talisman": true, "use_artifact": true}
	var skilled: Dictionary = TribulationRunner.run_many(
		content, "qi_condensation", "manual_optimal", 400, 1, prepared
	)
	var naive: Dictionary = TribulationRunner.run_many(
		content, "qi_condensation", "naive", 400, 1, {}
	)
	var skilled_rate: float = float(skilled.get("ascend_rate", 0.0))
	var naive_rate: float = float(naive.get("ascend_rate", 0.0))
	assert_true(skilled_rate >= 0.70 and skilled_rate <= 0.85, str(skilled_rate))
	assert_true(naive_rate >= 0.25 and naive_rate <= 0.40, str(naive_rate))


func test_qi_gate_needs_foundation_pill_or_insight() -> void:
	var content: ContentDB = _content()
	var state: GameState = GameState.new()
	state.life_started = true
	state.realm_id = "qi_condensation"
	state.stage_index = 9
	state.qi = 3000.0
	state.insight = 8.0
	assert_eq(TribulationPrep.block_key(state, content), "ui.tribulation_need_pill")
	state.insight = 40.0
	assert_eq(TribulationPrep.block_key(state, content), "")
