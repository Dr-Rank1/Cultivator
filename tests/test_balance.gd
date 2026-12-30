extends GutTest


func test_balance_bot_early_contracts() -> void:
	var content: ContentDB = ContentDB.new()
	content.load_from_dir()
	var bot_script: GDScript = load("res://tools/bot_player.gd")
	var bot: RefCounted = bot_script.new(content, "casual", 1)
	bot.set("stop_realm", "qi_condensation")
	var row: Dictionary = bot.play()
	assert_false(bool(row.get("soft_lock", false)))
	var times: Dictionary = row.get("times", {})
	assert_true(times.has("first_minor"))
	assert_true(times.has("qi_condensation"))
	assert_lt(float(times["first_minor"]) / 60.0, 3.0)
	assert_lt(float(times["qi_condensation"]) / 60.0, 15.0)


func test_balance_pool_restores_seed_order() -> void:
	var pool: GDScript = load("res://tools/balance_pool.gd")
	var list: Array = pool.jobs("mixed", 7, 10)
	assert_eq(list[4], ["casual", 14])
	var parts: Array = [[], [], []]
	for i: int in list.size():
		parts[i % 3].append(list[i])
	assert_eq(pool.merge(parts, 7), list)


func test_content_counts_hold() -> void:
	var content: ContentDB = ContentDB.new()
	content.load_from_dir()
	assert_eq(content.techniques.size(), 50)
	assert_eq(content.items.size(), 120)
	assert_eq(content.recipes.size(), 30)
	assert_eq(content.artifacts.size(), 40)
	assert_eq(content.events.size(), 66)
	assert_eq(content.region_order.size(), 5)
	assert_eq(content.sect_missions.size(), 36)
	assert_eq(content.relics.size(), 40)
	assert_eq(content.achievements.size(), 60)
	var regular: int = 0
	var bosses: int = 0
	for enemy_id: String in content.enemies.keys():
		var enemy: Dictionary = content.enemies[enemy_id]
		if bool(enemy.get("rival", false)):
			continue
		if bool(enemy.get("boss", false)):
			bosses += 1
		else:
			regular += 1
	assert_eq(regular, 60)
	assert_eq(bosses, 10)


func _rate(content: ContentDB, enemy_id: String, policy: String, prepared: bool) -> float:
	var carried: Array[String] = DuelRunner.realm_loadout(content, enemy_id)
	var runs: int = 10 if prepared else 20
	var row: Dictionary = DuelRunner.run_many(content, enemy_id, carried, policy, runs, 1, prepared)
	return float(row["win_rate"])


func test_later_bosses_fit_the_realm_loadout() -> void:
	var content: ContentDB = ContentDB.new()
	content.load_from_dir()
	assert_eq(DuelRunner.realm_loadout(content, "mist_sovereign"), Loadout.starters(content))
	assert_eq(DuelRunner.realm_loadout(content, "rime_regent").size(), 7)
	# One boss per realm, on a small sample. docs/BALANCE_LOG.md has all eleven over 300 runs.
	for enemy_id: String in ["peak_tyrant", "iron_rival", "sunken_choir", "rime_regent"]:
		assert_between(_rate(content, enemy_id, "manual_optimal", false), 0.25, 0.75, enemy_id)
		assert_gte(_rate(content, enemy_id, "manual_optimal", true), 0.8, enemy_id)
	assert_gte(_rate(content, "iron_rival", "auto", true), 0.4, "prepared auto-battle")


func test_skilled_play_guards_basic_attacks_in_large_loadouts() -> void:
	var content: ContentDB = ContentDB.new()
	content.load_from_dir()
	var combat: CombatSim = CombatSim.new(SimRng.new(1), content)
	combat.start("iron_rival", DuelRunner.realm_loadout(content, "iron_rival"), "foundation")
	combat.state.telegraph_left = 5
	combat.state.enemy.basic_cd = 1
	CombatPolicy.act(combat, "manual_optimal")
	assert_true(combat.state.player.guarding)
	combat.state.enemy.basic_cd = 6
	CombatPolicy.act(combat, "manual_optimal")
	assert_false(combat.state.player.guarding)


func test_auto_battle_holds_the_chain_in_large_loadouts() -> void:
	var content: ContentDB = ContentDB.new()
	content.load_from_dir()
	var loadout: Array[String] = Loadout.starters(content)
	loadout.append("cloud_slash")
	var combat: CombatSim = CombatSim.new(SimRng.new(1), content)
	combat.start("iron_rival", loadout, "foundation")
	var player: CombatActor = combat.state.player
	player.last_element = "fire"
	player.cooldowns["stone_fist"] = 10
	CombatPolicy.act(combat, "auto")
	assert_eq(player.last_element, "fire")
	player.cooldowns["stone_fist"] = 30
	CombatPolicy.act(combat, "auto")
	assert_eq(player.last_element, "wood")
	player.last_element = "earth"
	CombatPolicy.act(combat, "auto")
	assert_true(player.cooldowns.has("cloud_slash"))
	assert_false(player.cooldowns.has("iron_needle"))
