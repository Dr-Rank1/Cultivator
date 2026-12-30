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


func _auto_wins(content: ContentDB, enemy_id: String, loadout: Array[String], runs: int) -> int:
	var realm_id: String = str((content.enemies[enemy_id] as Dictionary)["realm_id"])
	var wins: int = 0
	for n: int in runs:
		var combat: CombatSim = CombatSim.new(SimRng.new(1 + n), content)
		combat.start(enemy_id, loadout, realm_id)
		while combat.state.outcome == "ongoing":
			CombatPolicy.act(combat, "auto")
			combat.tick()
		if combat.state.outcome == "victory":
			wins += 1
	return wins


func test_auto_battle_can_beat_earth_bosses() -> void:
	var content: ContentDB = ContentDB.new()
	content.load_from_dir()
	var loadout: Array[String] = Loadout.starters(content)
	for enemy_id: String in ["iron_rival", "canyon_iron_tyrant", "frostpeak_remnant"]:
		assert_between(_auto_wins(content, enemy_id, loadout, 20), 4, 14, enemy_id)
	for enemy_id: String in ["iron_rival", "frostpeak_remnant"]:
		var state: GameState = GameState.new()
		state.realm_id = str((content.enemies[enemy_id] as Dictionary)["realm_id"])
		Loadout.grant_realm(state, content)
		var carried: Array[String] = Loadout.active(state, content)
		assert_gte(_auto_wins(content, enemy_id, carried, 20), 4, enemy_id + " realm loadout")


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
