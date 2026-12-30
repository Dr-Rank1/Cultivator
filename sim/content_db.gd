class_name ContentDB
extends RefCounted

## Loads JSON content into typed dictionaries.

var tuning: Dictionary = {}
var combat_tuning: Dictionary = {}
var tribulation_tuning: Dictionary = {}
var realms: Dictionary = {}
var techniques: Dictionary = {}
var origins: Dictionary = {}
var enemies: Dictionary = {}
var loot_tables: Dictionary = {}
var tribulation: Dictionary = {}
var world_tuning: Dictionary = {}
var regions: Dictionary = {}
var region_order: Array[String] = []
var nodes: Dictionary = {}
var events: Dictionary = {}
var event_order: Array[String] = []
var region_events: Dictionary = {}
var item_tuning: Dictionary = {}
var items: Dictionary = {}
var recipes: Dictionary = {}
var artifacts: Dictionary = {}
var cave_tuning: Dictionary = {}
var cave_buildings: Dictionary = {}
var sect_tuning: Dictionary = {}
var sects: Dictionary = {}
var sect_missions: Dictionary = {}
var sect_shop: Dictionary = {}
var secret_tuning: Dictionary = {}
var relics: Dictionary = {}
var meta_tuning: Dictionary = {}
var dao_nodes: Dictionary = {}
var achievements: Dictionary = {}
var mandates: Dictionary = {}
var tutorial_steps: Array = []
var tutorial_hints: Array = []
var drops: Dictionary = {}
var honors: Dictionary = {}
var load_errors: Array[String] = []


func load_from_dir(root: String = "res://data") -> void:
	load_errors.clear()
	tuning = _read_json(root.path_join("tuning/core.json"))
	combat_tuning = _read_json(root.path_join("tuning/combat.json"))
	tribulation_tuning = _read_json(root.path_join("tuning/tribulation.json"))
	tribulation = _read_json(root.path_join("tribulation.json"))
	var realm_file: Dictionary = _read_json(root.path_join("realms.json"))
	realms = _index_by_id(realm_file.get("realms", []), "realms")
	var tech_file: Dictionary = _read_json(root.path_join("techniques.json"))
	techniques = _index_by_id(tech_file.get("techniques", []), "techniques")
	var origin_file: Dictionary = _read_json(root.path_join("origins.json"))
	origins = _index_by_id(origin_file.get("origins", []), "origins")
	var enemy_file: Dictionary = _read_json(root.path_join("enemies.json"))
	enemies = _index_by_id(enemy_file.get("enemies", []), "enemies")
	var loot_file: Dictionary = _read_json(root.path_join("loot.json"))
	loot_tables = _index_by_id(loot_file.get("tables", []), "loot")
	world_tuning = _read_json(root.path_join("tuning/world.json"))
	drops = _read_json(root.path_join("drops.json"))
	honors = _read_json(root.path_join("honors.json"))
	var world_file: Dictionary = _read_json(root.path_join("world.json"))
	_load_world(world_file)
	var event_file: Dictionary = _read_json(root.path_join("events/index.json"))
	_load_events(event_file)
	item_tuning = _read_json(root.path_join("tuning/items.json"))
	items = _index_by_id(_read_json(root.path_join("items.json")).get("items", []), "items")
	recipes = _index_by_id(_read_json(root.path_join("recipes.json")).get("recipes", []), "recipes")
	artifacts = _index_by_id(
		_read_json(root.path_join("artifacts.json")).get("artifacts", []), "artifacts"
	)
	cave_tuning = _read_json(root.path_join("tuning/cave.json"))
	cave_buildings = _index_by_id(
		_read_json(root.path_join("cave.json")).get("buildings", []), "cave"
	)
	sect_tuning = _read_json(root.path_join("tuning/sects.json"))
	var sect_file: Dictionary = _read_json(root.path_join("sects.json"))
	sects = _index_by_id(sect_file.get("sects", []), "sects")
	sect_missions = _index_by_id(sect_file.get("missions", []), "missions")
	sect_shop = _index_by_id(sect_file.get("shop", []), "shop")
	secret_tuning = _read_json(root.path_join("tuning/secret.json"))
	relics = _index_by_id(_read_json(root.path_join("relics.json")).get("relics", []), "relics")
	meta_tuning = _read_json(root.path_join("tuning/meta.json"))
	dao_nodes = _index_by_id(_read_json(root.path_join("dao_tree.json")).get("nodes", []), "dao")
	achievements = _index_by_id(
		_read_json(root.path_join("achievements.json")).get("achievements", []), "achievements"
	)
	mandates = _index_by_id(
		_read_json(root.path_join("mandates.json")).get("mandates", []), "mandates"
	)
	var tutorial: Dictionary = _read_json(root.path_join("tutorial.json"))
	tutorial_steps = tutorial.get("steps", [])
	tutorial_hints = tutorial.get("hints", [])


func tuning_float(key: String, fallback: float) -> float:
	if tuning.has(key):
		return float(tuning[key])
	return fallback


func combat_float(key: String, fallback: float) -> float:
	if combat_tuning.has(key):
		return float(combat_tuning[key])
	return fallback


func combat_int(key: String, fallback: int) -> int:
	return int(combat_float(key, float(fallback)))


func trib_float(key: String, fallback: float) -> float:
	if tribulation_tuning.has(key):
		return float(tribulation_tuning[key])
	return fallback


func trib_int(key: String, fallback: int) -> int:
	return int(trib_float(key, float(fallback)))


func world_float(key: String, fallback: float) -> float:
	if world_tuning.has(key):
		return float(world_tuning[key])
	return fallback


func item_float(key: String, fallback: float) -> float:
	if item_tuning.has(key):
		return float(item_tuning[key])
	return fallback


func region(region_id: String) -> Dictionary:
	if not regions.has(region_id):
		return {}
	return regions[region_id]


func tribulation_realm(realm_id: String) -> Dictionary:
	var realms_data: Variant = tribulation.get("realms", {})
	if typeof(realms_data) != TYPE_DICTIONARY:
		return {}
	var indexed: Dictionary = realms_data
	if not indexed.has(realm_id):
		return {}
	var record: Variant = indexed[realm_id]
	if typeof(record) != TYPE_DICTIONARY:
		return {}
	return record


func heart_nodes() -> Array:
	var nodes: Variant = tribulation.get("heart_nodes", [])
	if typeof(nodes) != TYPE_ARRAY:
		return []
	return nodes


func has_realm(realm_id: String) -> bool:
	return realms.has(realm_id)


func _realm_record(realm_id: String) -> Dictionary:
	if not realms.has(realm_id):
		return {}
	return realms[realm_id]


func stage_count(realm_id: String) -> int:
	return int(_realm_record(realm_id).get("stages", 0))


func qi_needed(realm_id: String, stage_index: int) -> float:
	var needed: Variant = _realm_record(realm_id).get("qi_needed", [])
	if typeof(needed) != TYPE_ARRAY:
		return 0.0
	var values: Array = needed
	if stage_index < 0 or stage_index >= values.size():
		return 0.0
	return float(values[stage_index])


func realm_qi_mult(realm_id: String) -> float:
	return float(_realm_record(realm_id).get("qi_mult", 1.0))


func realm_order(realm_id: String) -> int:
	return int(_realm_record(realm_id).get("order", 0))


func lifespan_add(realm_id: String) -> float:
	return float(_realm_record(realm_id).get("lifespan_add", 0.0))


func gate_qi(realm_id: String) -> float:
	return float(_realm_record(realm_id).get("gate_qi", 0.0))


func next_realm_id(realm_id: String) -> String:
	var order: int = realm_order(realm_id)
	for other_id: String in realms.keys():
		if realm_order(other_id) == order + 1:
			return other_id
	return ""


func realm_name_key(realm_id: String) -> String:
	return str(_realm_record(realm_id).get("name_key", "realm.body_tempering"))


func _load_world(world_file: Dictionary) -> void:
	regions.clear()
	region_order.clear()
	nodes = _index_by_id(world_file.get("nodes", []), "nodes")
	var rows: Variant = world_file.get("regions", [])
	if typeof(rows) != TYPE_ARRAY:
		load_errors.append("regions is not an array")
		return
	for row: Variant in rows:
		if typeof(row) != TYPE_DICTIONARY:
			load_errors.append("region row is not an object")
			continue
		var record: Dictionary = row
		var region_id: String = str(record.get("id", ""))
		if region_id.is_empty():
			load_errors.append("region row missing id")
			continue
		regions[region_id] = record
		region_order.append(region_id)


func _load_events(event_file: Dictionary) -> void:
	events.clear()
	event_order.clear()
	region_events.clear()
	var rows: Variant = event_file.get("events", [])
	if typeof(rows) != TYPE_ARRAY:
		load_errors.append("events is not an array")
		return
	for row: Variant in rows:
		if typeof(row) != TYPE_DICTIONARY:
			load_errors.append("event row is not an object")
			continue
		var record: Dictionary = row
		var event_id: String = str(record.get("id", ""))
		if event_id.is_empty():
			load_errors.append("event row missing id")
			continue
		events[event_id] = record
		event_order.append(event_id)
		var home: String = str(record.get("region_id", ""))
		if not region_events.has(home):
			region_events[home] = []
		(region_events[home] as Array).append(event_id)


func _index_by_id(rows: Variant, label: String) -> Dictionary:
	var indexed: Dictionary = {}
	if typeof(rows) != TYPE_ARRAY:
		load_errors.append("%s is not an array" % label)
		return indexed
	for row: Variant in rows:
		if typeof(row) != TYPE_DICTIONARY:
			load_errors.append("%s row is not an object" % label)
			continue
		var record: Dictionary = row
		var id_value: String = str(record.get("id", ""))
		if id_value.is_empty():
			load_errors.append("%s row missing id" % label)
			continue
		indexed[id_value] = record
	return indexed


func _read_json(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		load_errors.append("missing %s" % path)
		return {}
	var file: FileAccess = FileAccess.open(path, FileAccess.READ)
	if file == null:
		load_errors.append("cannot read %s" % path)
		return {}
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		load_errors.append("invalid json %s" % path)
		return {}
	return parsed
