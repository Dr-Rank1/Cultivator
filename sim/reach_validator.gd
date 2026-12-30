class_name ReachValidator
extends RefCounted

## Fails when content exists in data but cannot be met, found, crafted, or learned.


func validate(db: ContentDB, i18n_keys: Dictionary) -> Array[String]:
	var errors: Array[String] = []
	var items: Dictionary = {"stones": true, "insight": true}
	var artifacts: Dictionary = {}
	var enemies: Dictionary = {}
	_walk_map(db, items, artifacts, enemies, errors)
	var secret: Dictionary = db.drops.get("secret", {})
	for raw: Variant in secret.get("materials", []):
		items[str(raw)] = true
	for shop_id: String in db.sect_shop.keys():
		items[str((db.sect_shop[shop_id] as Dictionary).get("item_id", ""))] = true
	for sect_id: String in db.sects.keys():
		enemies[str((db.sects[sect_id] as Dictionary).get("rival_id", ""))] = true
	_craft(db, items, errors)
	for item_id: Variant in items.keys():
		if not db.items.has(item_id) and not ["stones", "insight"].has(item_id):
			errors.append("drop of unknown item %s" % item_id)
	for mission_id: String in db.sect_missions.keys():
		var need: String = str((db.sect_missions[mission_id] as Dictionary).get("item_id", ""))
		if need != "" and not items.has(need):
			errors.append("mission %s needs unreachable %s" % [mission_id, need])
	_missing(db.items, items, "item", errors)
	_missing(db.artifacts, artifacts, "artifact", errors)
	_missing(db.enemies, enemies, "enemy", errors)
	_check_enemies(db, errors)
	for tech_id: String in db.techniques.keys():
		if Loadout.source(db, tech_id).is_empty():
			errors.append("technique %s cannot be learned" % tech_id)
	var heavens: Array = db.drops.get("heavens", [])
	if heavens.size() != 4:
		errors.append("expected 4 locked heavens")
	for raw: Variant in heavens:
		if not i18n_keys.has(str((raw as Dictionary).get("name_key", ""))):
			errors.append("heaven missing i18n")
	return errors


func _walk_map(
	db: ContentDB,
	items: Dictionary,
	artifacts: Dictionary,
	enemies: Dictionary,
	errors: Array[String]
) -> void:
	var table: Dictionary = db.drops.get("enemies", {})
	for node_id: String in db.nodes.keys():
		var node: Dictionary = db.nodes[node_id]
		var loot: Dictionary = db.loot_tables.get(str(node.get("loot_id", "")), {})
		for roll: Variant in loot.get("rolls", []):
			var drop: String = str((roll as Dictionary).get("item", ""))
			if db.artifacts.has(drop):
				artifacts[drop] = true
			else:
				items[drop] = true
		if node.has("gather_item"):
			items[str(node["gather_item"])] = true
			items["herbs"] = true
		for enemy_id: String in WorldDrops.pool(db, node_id):
			if not db.enemies.has(enemy_id):
				errors.append("node %s bad pool enemy %s" % [node_id, enemy_id])
			enemies[enemy_id] = true
			var row: Dictionary = table.get(enemy_id, {})
			for key: String in ["mat", "extra"]:
				if row.has(key):
					items[str(row[key])] = true
			if row.has("teach") and not db.techniques.has(str(row["teach"])):
				errors.append("enemy %s teaches unknown %s" % [enemy_id, row["teach"]])
	for region_id: String in db.region_order:
		var region: Dictionary = WorldDrops.region(db, region_id)
		for raw: Variant in region.get("gather", []) + region.get("cache", []):
			items[str(raw)] = true
		for raw: Variant in region.get("artifacts", []):
			if not db.artifacts.has(str(raw)):
				errors.append("region %s bad artifact %s" % [region_id, raw])
			artifacts[str(raw)] = true


func _craft(db: ContentDB, items: Dictionary, errors: Array[String]) -> void:
	var left: Array = db.recipes.keys()
	var moved: bool = true
	while moved:
		moved = false
		for recipe_id: String in left.duplicate():
			var recipe: Dictionary = db.recipes[recipe_id]
			var ready: bool = true
			for item_id: String in (recipe.get("cost", {}) as Dictionary).keys():
				ready = ready and items.has(item_id)
			if ready:
				items[str(recipe.get("output", ""))] = true
				left.erase(recipe_id)
				moved = true
	for recipe_id: String in left:
		errors.append("recipe %s cannot be crafted" % recipe_id)


func _missing(all: Dictionary, found: Dictionary, label: String, errors: Array[String]) -> void:
	for id: String in all.keys():
		if not found.has(id):
			errors.append("%s %s is unreachable" % [label, id])


func _check_enemies(db: ContentDB, errors: Array[String]) -> void:
	var spread: Dictionary = {}
	for enemy_id: String in db.enemies.keys():
		var enemy: Dictionary = db.enemies[enemy_id]
		if bool(enemy.get("boss", false)):
			if (enemy.get("phases", []) as Array).size() < 2:
				errors.append("boss %s needs phases" % enemy_id)
			continue
		spread["%d:%s" % [int(enemy.get("tier", 0)), str(enemy.get("element", ""))]] = true
	for tier: int in [1, 2, 3, 4, 5]:
		for element: String in CombatMath.ELEMENTS:
			if not spread.has("%d:%s" % [tier, element]):
				errors.append("tier %d has no %s enemy" % [tier, element])
