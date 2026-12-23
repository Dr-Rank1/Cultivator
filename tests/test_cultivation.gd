extends GutTest


func _content() -> ContentDB:
	var content: ContentDB = ContentDB.new()
	content.load_from_dir()
	return content


func _sim(seed_value: int = 1) -> GameSim:
	var clock: ManualClock = ManualClock.new()
	var sim: GameSim = GameSim.new(SimRng.new(seed_value), clock, _content())
	sim.prepare_new_life()
	return sim


func _begin_mixed(sim: GameSim) -> void:
	sim.state.root_tier = "mixed"
	sim.apply_command(SimCommand.new("set_name", {"name": "Lin"}))
	sim.apply_command(SimCommand.new("choose_origin", {"origin_id": "orphan"}))
	assert_true(sim.apply_command(SimCommand.new("begin_life")).ok)


func test_qi_formula_hand_example() -> void:
	var sim: GameSim = _sim()
	_begin_mixed(sim)
	var base: float = _content().tuning_float("qi_base_per_second", 1.0)
	assert_almost_eq(sim.qi_per_second(), base, 0.0001)
	sim.state.root_tier = "heavenly"
	assert_almost_eq(sim.qi_per_second(), base * 2.0, 0.0001)
	sim.state.root_tier = "chaotic"
	sim.state.realm_id = "qi_condensation"
	assert_almost_eq(sim.qi_per_second(), base * 0.7 * 1.4, 0.0001)


func test_first_minor_breakthrough_costs_ninety() -> void:
	var sim: GameSim = _sim()
	_begin_mixed(sim)
	var base: float = _content().tuning_float("qi_base_per_second", 1.0)
	sim.advance(90.0 / base)
	assert_almost_eq(sim.state.qi, 90.0, 0.001)
	assert_true(sim.apply_command(SimCommand.new("breakthrough")).ok)
	assert_eq(sim.state.stage_index, 1)
	assert_almost_eq(sim.state.qi, 0.0, 0.001)


func test_breakthrough_blocked_until_qi_full() -> void:
	var sim: GameSim = _sim()
	_begin_mixed(sim)
	var result: SimResult = sim.apply_command(SimCommand.new("breakthrough"))
	assert_false(result.ok)
	assert_eq(result.error_key, "ui.break_need_qi")


func test_major_gate_opens_tribulation() -> void:
	var sim: GameSim = _sim()
	_begin_mixed(sim)
	sim.state.stage_index = 9
	sim.state.qi = 40.0
	assert_eq(sim.breakthrough_block_key(), "ui.break_need_qi")
	sim.state.qi = 100.0
	assert_eq(sim.breakthrough_block_key(), "")
	assert_true(sim.at_major_gate())
	var result: SimResult = sim.apply_command(SimCommand.new("breakthrough"))
	assert_false(result.ok)
	assert_eq(result.error_key, "ui.tribulation_prep")
	assert_almost_eq(sim.state.qi, 100.0, 0.001)


func test_breath_perfect_good_and_miss() -> void:
	var sim: GameSim = _sim()
	_begin_mixed(sim)
	sim.state.breath_phase = 0.0
	var perfect: SimResult = sim.apply_command(SimCommand.new("breath_tap"))
	assert_eq(str(perfect.data.get("grade", "")), "perfect")
	assert_almost_eq(sim.state.qi, 8.0, 0.001)
	sim.state.breath_phase = 0.0
	var second: SimResult = sim.apply_command(SimCommand.new("breath_tap"))
	assert_eq(str(second.data.get("grade", "")), "perfect")
	assert_almost_eq(sim.state.qi, 8.0 + 8.0 * 1.01, 0.001)
	sim.state.breath_phase = 0.08
	var good: SimResult = sim.apply_command(SimCommand.new("breath_tap"))
	assert_eq(str(good.data.get("grade", "")), "good")
	sim.state.breath_phase = 0.5
	var miss: SimResult = sim.apply_command(SimCommand.new("breath_tap"))
	assert_eq(str(miss.data.get("grade", "")), "miss")
	assert_eq(sim.state.breath_combo, 0)


func test_same_seed_same_life() -> void:
	var a: GameSim = _sim(42)
	var b: GameSim = _sim(42)
	assert_eq(a.state.root_tier, b.state.root_tier)
	assert_eq(a.state.root_weights, b.state.root_weights)
	assert_eq(a.state.root_primary, b.state.root_primary)
	_begin_mixed(a)
	_begin_mixed(b)
	a.advance(30.0)
	b.advance(30.0)
	assert_almost_eq(a.state.qi, b.state.qi, 0.0001)
	assert_eq(a.state.insight, 8.0)


func test_offline_is_forty_two_percent_of_online() -> void:
	var online: GameSim = _sim(3)
	var offline: GameSim = _sim(3)
	_begin_mixed(online)
	_begin_mixed(offline)
	online.advance(100.0)
	offline.advance_mode(100.0, "offline")
	assert_almost_eq(offline.state.qi, online.state.qi * 0.42, 0.001)
	var delta: float = absf(offline.state.qi - online.state.qi * 0.42)
	assert_true(delta <= online.state.qi * 0.01)


func test_idle_aging_hand_example() -> void:
	var sim: GameSim = _sim()
	_begin_mixed(sim)
	sim.advance(120.0)
	assert_almost_eq(sim.state.age_years, 0.5 / 12.0, 0.0001)
	assert_eq(sim.state.lifespan_years, 120.0)


func test_natural_death_sets_flag() -> void:
	var sim: GameSim = _sim()
	_begin_mixed(sim)
	sim.state.age_years = sim.state.lifespan_years
	sim.advance(1.0)
	assert_true(sim.state.dead)
	var drained: Array[SimEvent] = sim.events.drain()
	var saw_death: bool = false
	for event: SimEvent in drained:
		if event.kind == "natural_death":
			saw_death = true
	assert_true(saw_death)


func test_seclusion_locked_before_qi_condensation() -> void:
	var sim: GameSim = _sim()
	_begin_mixed(sim)
	var result: SimResult = sim.apply_command(SimCommand.new("start_seclusion", {"seconds": 60.0}))
	assert_false(result.ok)
	assert_eq(result.error_key, "ui.seclusion_locked")


func test_seclusion_rate_and_cap() -> void:
	var sim: GameSim = _sim()
	_begin_mixed(sim)
	sim.state.realm_id = "qi_condensation"
	var started: SimResult = sim.apply_command(
		SimCommand.new("start_seclusion", {"seconds": 100000.0})
	)
	assert_true(started.ok)
	assert_almost_eq(sim.state.seclusion_remaining, 8.0 * 3600.0, 0.001)
	sim.state.seclusion_remaining = 10.0
	var before: float = sim.state.qi
	sim.advance(10.0)
	var base: float = _content().tuning_float("qi_base_per_second", 1.0)
	var expected: float = base * 1.4 * 1.35 * 10.0
	assert_almost_eq(sim.state.qi - before, expected, 0.001)
	assert_almost_eq(sim.state.seclusion_remaining, 0.0, 0.001)


func test_root_tier_distribution_over_100000_rolls() -> void:
	var content: ContentDB = _content()
	var rng: SimRng = SimRng.new(7)
	var counts: Dictionary = {"heavenly": 0, "true": 0, "mixed": 0, "chaotic": 0}
	for _i: int in 100000:
		var root: SpiritRoot = SpiritRoot.roll(rng, content)
		counts[root.tier] = int(counts[root.tier]) + 1
	var expected: Dictionary = {
		"heavenly": 0.04,
		"true": 0.18,
		"mixed": 0.38,
		"chaotic": 0.40,
	}
	for tier: String in expected.keys():
		var rate: float = float(counts[tier]) / 100000.0
		assert_almost_eq(rate, float(expected[tier]), 0.01)
