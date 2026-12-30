extends GutTest

var db: ContentDB


func before_all() -> void:
	db = ContentDB.new()
	db.load_from_dir()


func _odds(prep: Dictionary) -> float:
	return float(TribulationOdds.band("qi_condensation", prep, db)["estimate"])


func test_each_insight_point_adds_one_percent() -> void:
	var bare: float = _odds({})
	assert_almost_eq(bare, 0.729, 0.001)
	assert_almost_eq(_odds({"tribulation_insight": 5}), bare + 0.05, 0.001)
	assert_almost_eq(_odds({"tribulation_insight": 10, "use_pill": true}), bare + 0.16, 0.001)
	assert_almost_eq(_odds({"tribulation_insight": 25, "use_pill": true}), 0.95, 0.001)


func test_low_dao_heart_gains_the_same() -> void:
	var bare: float = _odds({"dao_heart": 20.0, "karma": -30.0})
	var more: float = _odds({"dao_heart": 20.0, "karma": -30.0, "tribulation_insight": 10})
	assert_lt(bare, 0.5)
	assert_almost_eq(more, bare + 0.10, 0.001)


func test_played_trials_match_the_estimate() -> void:
	var prep: Dictionary = {"tribulation_insight": 15, "use_pill": true}
	var played: Dictionary = TribulationRunner.run_many(
		db, "qi_condensation", "manual_optimal", 300, 1, prep
	)
	assert_almost_eq(float(played["ascend_rate"]), _odds(prep), 0.05)


func test_nothing_prepared_changes_nothing() -> void:
	assert_eq(TribulationOdds.rescue({"dao_heart": 50.0}, db), 0.0)


func test_resolve_survives_a_snapshot() -> void:
	var sim: TribulationSim = TribulationSim.new(SimRng.new(3), db)
	sim.start("foundation", {"tribulation_insight": 10})
	var again: TribulationSim = TribulationSim.new(SimRng.new(1), db)
	again.restore(sim.state.to_dict())
	assert_gt(sim.state.rescue, 0.0)
	assert_eq(again.state.rescue, sim.state.rescue)


func test_insight_widens_the_guard_in_the_rain() -> void:
	var state: GameState = GameState.new()
	state.realm_id = "body_tempering"
	var bare: float = float(TribulationPrep.preview(state, db, {})["estimate"])
	state.tribulation_insight = 10
	assert_almost_eq(float(TrialInfo.insight_effect(state, db)["seconds"]), 0.2, 0.001)
	assert_gt(float(TribulationPrep.preview(state, db, {})["estimate"]), bare)


func test_guard_aids_narrow_the_band() -> void:
	var bare: Dictionary = TribulationOdds.band("foundation", {}, db)
	var aided: Dictionary = TribulationOdds.band("foundation", {"use_talisman": true}, db)
	assert_gt(float(aided["low"]), float(bare["low"]))
	assert_almost_eq(float(TrialInfo.aid_effect("use_artifact", db)["seconds"]), 0.2, 0.001)
