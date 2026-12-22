extends GutTest


func _make_sim(clock: ManualClock) -> GameSim:
	var content: ContentDB = ContentDB.new()
	content.load_from_dir()
	return GameSim.new(SimRng.new(1), clock, content)


func test_tick_pipeline_10hz() -> void:
	var pipeline: TickPipeline = TickPipeline.new(10.0, 5)
	assert_eq(pipeline.consume(0.05), 0)
	assert_eq(pipeline.consume(0.05), 1)
	assert_eq(pipeline.consume(1.0), 5)


func test_online_and_offline_qi_match_within_one_percent() -> void:
	var clock_a: ManualClock = ManualClock.new()
	var clock_b: ManualClock = ManualClock.new()
	var online: GameSim = _make_sim(clock_a)
	var offline: GameSim = _make_sim(clock_b)
	online.state.life_started = true
	offline.state.life_started = true
	var seconds: float = 120.0
	var steps: int = int(seconds / 0.1)
	for _i: int in steps:
		online.process_frame(0.1)
		clock_a.advance(0.1)
	offline.advance(seconds)
	var delta: float = absf(online.state.qi - offline.state.qi)
	assert_true(delta <= online.state.qi * 0.01 + 0.001)


func test_long_offline_chunks_match_short_advance() -> void:
	var clock_a: ManualClock = ManualClock.new()
	var clock_b: ManualClock = ManualClock.new()
	var fine: GameSim = _make_sim(clock_a)
	var chunked: GameSim = _make_sim(clock_b)
	fine.state.life_started = true
	chunked.state.life_started = true
	fine.advance(900.0)
	chunked.advance(900.0)
	assert_almost_eq(fine.state.qi, chunked.state.qi, 0.001)


func test_clock_backwards_gives_no_offline_gain() -> void:
	var clock: ManualClock = ManualClock.new(1000.0)
	var sim: GameSim = _make_sim(clock)
	sim.state.last_unix = 1000.0
	clock.set_unix(900.0)
	var gained: float = sim.apply_offline()
	assert_eq(gained, 0.0)
	assert_eq(sim.state.qi, 0.0)


func test_clock_jump_is_capped() -> void:
	var clock: ManualClock = ManualClock.new(1000.0)
	var sim: GameSim = _make_sim(clock)
	sim.state.last_unix = 1000.0
	clock.set_unix(1000.0 + 100000.0)
	var gained: float = sim.apply_offline()
	assert_eq(gained, 28800.0)
