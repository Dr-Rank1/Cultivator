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


func test_content_counts_hold() -> void:
	var content: ContentDB = ContentDB.new()
	content.load_from_dir()
	assert_eq(content.techniques.size(), 50)
	assert_eq(content.items.size(), 120)
	assert_eq(content.recipes.size(), 30)
	assert_eq(content.artifacts.size(), 40)
	assert_eq(content.events.size(), 60)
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
