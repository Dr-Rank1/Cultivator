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


func test_auto_battle_can_beat_earth_bosses() -> void:
	var content: ContentDB = ContentDB.new()
	content.load_from_dir()
	var loadout: Array[String] = Loadout.starters(content)
	for enemy_id: String in ["iron_rival", "canyon_iron_tyrant", "frostpeak_remnant"]:
		var realm_id: String = str((content.enemies[enemy_id] as Dictionary)["realm_id"])
		var wins: int = 0
		for n: int in 30:
			var combat: CombatSim = CombatSim.new(SimRng.new(1 + n), content)
			combat.start(enemy_id, loadout, realm_id)
			while combat.state.outcome == "ongoing":
				CombatPolicy.act(combat, "auto")
				combat.tick()
			if combat.state.outcome == "victory":
				wins += 1
		assert_between(wins, 6, 20, enemy_id)
