extends GutTest


func _content() -> ContentDB:
	var content: ContentDB = ContentDB.new()
	content.load_from_dir()
	return content


func _sim(seed_value: int = 1) -> CombatSim:
	var content: ContentDB = _content()
	var sim: CombatSim = CombatSim.new(SimRng.new(seed_value), content)
	var loadout: Array[String] = ["basic_strike", "cinder_palm", "stone_fist", "iron_needle"]
	sim.start("dew_hare", loadout)
	return sim


func test_element_multipliers_for_all_25_pairs() -> void:
	var content: ContentDB = _content()
	var overcomes: Dictionary = {
		"wood": "earth",
		"earth": "water",
		"water": "fire",
		"fire": "metal",
		"metal": "wood",
	}
	for attacker: String in CombatMath.ELEMENTS:
		for defender: String in CombatMath.ELEMENTS:
			var expected: float = 1.0
			if str(overcomes.get(attacker, "")) == defender:
				expected = 1.5
			elif str(overcomes.get(defender, "")) == attacker:
				expected = 0.75
			assert_almost_eq(CombatMath.element_mult(attacker, defender, content), expected, 0.0001)


func test_resonance_gain_repeat_and_reset() -> void:
	var content: ContentDB = _content()
	assert_eq(CombatMath.next_resonance("", 0, "wood", content), 0)
	assert_eq(CombatMath.next_resonance("wood", 0, "fire", content), 1)
	assert_eq(CombatMath.next_resonance("fire", 1, "fire", content), 1)
	assert_eq(CombatMath.next_resonance("fire", 1, "earth", content), 2)
	assert_eq(CombatMath.next_resonance("earth", 2, "wood", content), 0)
	assert_eq(CombatMath.next_resonance("water", 4, "wood", content), 4)
	assert_almost_eq(CombatMath.resonance_mult(2, content), 1.2, 0.0001)


func test_damage_hand_example() -> void:
	var raw: float = CombatMath.raw_damage(10.0, 20.0, 10.0, 1.5, 1.0, 1.0)
	assert_almost_eq(raw, 10.0, 0.0001)


func test_cooldown_and_qi_cost() -> void:
	var sim: CombatSim = _sim()
	var before: float = sim.state.player.qi
	assert_true(sim.apply_command("cast", {"technique_id": "basic_strike"}).ok)
	assert_almost_eq(sim.state.player.qi, before - 6.0, 0.0001)
	assert_eq(int(sim.state.player.cooldowns.get("basic_strike", 0)), 20)
	assert_false(sim.apply_command("cast", {"technique_id": "basic_strike"}).ok)
	for _i: int in 20:
		sim.tick()
	assert_eq(int(sim.state.player.cooldowns.get("basic_strike", 0)), 0)
	sim.state.player.qi = 6.0
	assert_true(sim.apply_command("cast", {"technique_id": "basic_strike"}).ok)


func test_telegraph_timing() -> void:
	var sim: CombatSim = _sim()
	assert_eq(sim.state.intent_id, "nip")
	assert_eq(sim.state.telegraph_left, 10)
	for _i: int in 9:
		sim.tick()
	assert_eq(sim.state.telegraph_left, 1)
	var hp_before: float = sim.state.player.hp
	sim.tick()
	assert_lt(sim.state.player.hp, hp_before)


func test_guard_mitigation() -> void:
	var open: CombatSim = _sim()
	var guarded: CombatSim = _sim()
	guarded.apply_command("guard_on")
	for _i: int in 10:
		open.tick()
		guarded.tick()
	var max_hp: float = open.state.player.max_hp
	var open_loss: float = max_hp - open.state.player.hp
	var guard_loss: float = max_hp - guarded.state.player.hp
	assert_gt(open_loss, 0.0)
	assert_almost_eq(guard_loss, open_loss * 0.4, 0.05)


func test_timing_assist_widens_parry_window() -> void:
	var content: ContentDB = _content()
	var sim: CombatSim = CombatSim.new(SimRng.new(1), content)
	var loadout: Array[String] = ["basic_strike"]
	sim.start("dew_hare", loadout, "body_tempering", true)
	for _i: int in 7:
		sim.tick()
	assert_eq(sim.state.telegraph_left, 3)
	assert_true(sim.apply_command("parry").ok)
	sim.state.enemy.basic_cd = 99
	var hp_before: float = sim.state.player.hp
	for _j: int in 3:
		sim.tick()
	assert_almost_eq(sim.state.player.hp, hp_before, 0.0001)
	assert_true(sim.state.enemy.has_status("stagger"))


func test_parry_negates_and_staggers() -> void:
	var sim: CombatSim = _sim()
	for _i: int in 9:
		sim.tick()
	assert_eq(sim.state.telegraph_left, 1)
	assert_true(sim.apply_command("parry").ok)
	sim.state.enemy.basic_cd = 99
	var hp_before: float = sim.state.player.hp
	sim.tick()
	assert_almost_eq(sim.state.player.hp, hp_before, 0.0001)
	assert_true(sim.state.enemy.has_status("stagger"))
	assert_eq(sim.state.enemy.status_ticks("stagger"), 8)


func test_status_refresh_and_expiry() -> void:
	var sim: CombatSim = _sim()
	sim.state.enemy.apply_status("burn", 40)
	sim.state.enemy.apply_status("burn", 40)
	assert_eq(sim.state.enemy.status_ticks("burn"), 40)
	for _i: int in 40:
		sim.tick()
	assert_false(sim.state.enemy.has_status("burn"))


func test_same_seed_same_duel() -> void:
	var a: Dictionary = DuelRunner.run_one(
		_content(), "mist_fox", ["basic_strike", "cinder_palm"], "auto", 7
	)
	var b: Dictionary = DuelRunner.run_one(
		_content(), "mist_fox", ["basic_strike", "cinder_palm"], "auto", 7
	)
	assert_eq(str(a.get("outcome", "")), str(b.get("outcome", "")))
	assert_eq(int(a.get("ticks", 0)), int(b.get("ticks", 0)))
	assert_almost_eq(float(a.get("damage_taken", 0.0)), float(b.get("damage_taken", 0.0)), 0.0001)


func test_boss_phase_transition() -> void:
	var content: ContentDB = _content()
	var sim: CombatSim = CombatSim.new(SimRng.new(1), content)
	var loadout: Array[String] = ["basic_strike"]
	sim.start("mist_sovereign", loadout)
	assert_eq(sim.state.phase, 1)
	sim.state.enemy.hp = sim.state.enemy.max_hp * 0.49
	sim.tick()
	assert_eq(sim.state.phase, 2)


func test_mid_fight_snapshot_round_trip() -> void:
	var content: ContentDB = _content()
	var sim: CombatSim = CombatSim.new(SimRng.new(3), content)
	var loadout: Array[String] = ["basic_strike", "cinder_palm", "stone_fist", "iron_needle"]
	sim.start("dew_hare", loadout)
	sim.apply_command("cast", {"technique_id": "basic_strike"})
	for _i: int in 8:
		sim.tick()
	var snap: Dictionary = sim.snapshot()
	var restored: CombatSim = CombatSim.new(SimRng.new(99), content)
	restored.restore(snap)
	assert_eq(JSON.stringify(restored.snapshot()), JSON.stringify(snap))
	sim.tick()
	restored.tick()
	assert_eq(JSON.stringify(restored.snapshot()), JSON.stringify(sim.snapshot()))


func test_hundred_thousand_ticks_per_second() -> void:
	var sim: CombatSim = _sim()
	sim.state.enemy.max_hp = 1000000.0
	sim.state.enemy.hp = 1000000.0
	sim.state.player.max_hp = 1000000.0
	sim.state.player.hp = 1000000.0
	for _w: int in 2000:
		sim.tick()
	var started: int = Time.get_ticks_usec()
	for _i: int in 100000:
		if sim.state.outcome != "ongoing":
			sim.state.outcome = "ongoing"
			sim.state.enemy.hp = sim.state.enemy.max_hp
			sim.state.player.hp = sim.state.player.max_hp
		sim.tick()
	var elapsed_s: float = float(Time.get_ticks_usec() - started) / 1000000.0
	# Shared CI runners are slower and noisier than the development PC.
	var budget_s: float = 3.0 if OS.has_environment("CI") else 1.0
	assert_lt(elapsed_s, budget_s, "100000 ticks took %.3f s" % elapsed_s)
