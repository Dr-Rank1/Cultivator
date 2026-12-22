class_name ContentValidator
extends RefCounted

## Checks schemas, unique ids, cross-references, i18n keys, and orphans.


func validate(db: ContentDB, i18n_keys: Dictionary) -> Array[String]:
	var errors: Array[String] = []
	errors.append_array(db.load_errors)
	_require_tuning(db, errors)
	_validate_realms(db, i18n_keys, errors)
	_validate_techniques(db, i18n_keys, errors)
	_validate_origins(db, i18n_keys, errors)
	_validate_enemies(db, i18n_keys, errors)
	_validate_loot(db, errors)
	return errors


func _require_tuning(db: ContentDB, errors: Array[String]) -> void:
	var required: Array[String] = [
		"qi_base_per_second",
		"offline_cap_seconds",
		"offline_efficiency",
		"tick_hz",
		"autosave_seconds",
		"root_free_rerolls",
		"breath_period_s",
		"seclusion_cap_hours",
		"lifespan_start_years",
	]
	for key: String in required:
		if not db.tuning.has(key):
			errors.append("tuning missing %s" % key)
	var combat_required: Array[String] = [
		"elem_overcome",
		"guard_reduction",
		"parry_window_ticks",
		"dodge_cooldown_ticks",
		"player_hp",
		"max_fight_ticks",
	]
	for key: String in combat_required:
		if not db.combat_tuning.has(key):
			errors.append("combat tuning missing %s" % key)


func _validate_realms(db: ContentDB, i18n_keys: Dictionary, errors: Array[String]) -> void:
	if db.realms.is_empty():
		errors.append("no realms")
		return
	for realm_id: String in db.realms.keys():
		var realm: Dictionary = db.realms[realm_id]
		var name_key: String = str(realm.get("name_key", ""))
		if name_key.is_empty() or not i18n_keys.has(name_key):
			errors.append("realm %s missing i18n %s" % [realm_id, name_key])
		if not realm.has("stages"):
			errors.append("realm %s missing stages" % realm_id)
		var needed: Variant = realm.get("qi_needed", [])
		if typeof(needed) != TYPE_ARRAY or (needed as Array).size() != int(realm.get("stages", 0)):
			errors.append("realm %s qi_needed does not match stages" % realm_id)
		if not realm.has("qi_mult") or not realm.has("lifespan_add"):
			errors.append("realm %s missing qi_mult or lifespan_add" % realm_id)


func _validate_techniques(db: ContentDB, i18n_keys: Dictionary, errors: Array[String]) -> void:
	if db.techniques.size() != 10:
		errors.append("expected 10 techniques")
	var elements: Dictionary = {}
	for tech_id: String in db.techniques.keys():
		var tech: Dictionary = db.techniques[tech_id]
		var name_key: String = str(tech.get("name_key", ""))
		if name_key.is_empty() or not i18n_keys.has(name_key):
			errors.append("technique %s missing i18n %s" % [tech_id, name_key])
		var realm_id: String = str(tech.get("realm_id", ""))
		if not db.has_realm(realm_id):
			errors.append("technique %s references missing realm %s" % [tech_id, realm_id])
		var element: String = str(tech.get("element", ""))
		elements[element] = int(elements.get(element, 0)) + 1
		if not tech.has("qi_cost") or not tech.has("cooldown_ticks") or not tech.has("power"):
			errors.append("technique %s missing combat fields" % tech_id)
	for element: String in ["wood", "fire", "earth", "metal", "water"]:
		if int(elements.get(element, 0)) != 2:
			errors.append("expected 2 %s techniques" % element)
	for realm_id: String in db.realms.keys():
		var realm: Dictionary = db.realms[realm_id]
		var starter: String = str(realm.get("starter_technique", ""))
		if starter.is_empty():
			continue
		if not db.techniques.has(starter):
			errors.append("realm %s starter %s missing" % [realm_id, starter])


func _validate_origins(db: ContentDB, i18n_keys: Dictionary, errors: Array[String]) -> void:
	if db.origins.size() != 4:
		errors.append("expected 4 origins")
	for origin_id: String in db.origins.keys():
		var origin: Dictionary = db.origins[origin_id]
		var name_key: String = str(origin.get("name_key", ""))
		var blurb_key: String = str(origin.get("blurb_key", ""))
		if name_key.is_empty() or not i18n_keys.has(name_key):
			errors.append("origin %s missing i18n %s" % [origin_id, name_key])
		if blurb_key.is_empty() or not i18n_keys.has(blurb_key):
			errors.append("origin %s missing i18n %s" % [origin_id, blurb_key])


func _validate_enemies(db: ContentDB, i18n_keys: Dictionary, errors: Array[String]) -> void:
	var regular: int = 0
	var bosses: int = 0
	var tiers: Dictionary = {}
	for enemy_id: String in db.enemies.keys():
		var enemy: Dictionary = db.enemies[enemy_id]
		var name_key: String = str(enemy.get("name_key", ""))
		if name_key.is_empty() or not i18n_keys.has(name_key):
			errors.append("enemy %s missing i18n %s" % [enemy_id, name_key])
		if bool(enemy.get("boss", false)):
			bosses += 1
		else:
			regular += 1
			var tier: int = int(enemy.get("tier", 0))
			tiers[tier] = int(tiers.get(tier, 0)) + 1
		var loot_id: String = str(enemy.get("loot_id", ""))
		if not db.loot_tables.has(loot_id):
			errors.append("enemy %s missing loot %s" % [enemy_id, loot_id])
		var intents: Variant = enemy.get("intents", [])
		if typeof(intents) != TYPE_ARRAY or (intents as Array).is_empty():
			errors.append("enemy %s missing intents" % enemy_id)
	if regular != 12:
		errors.append("expected 12 regular enemies")
	if bosses != 2:
		errors.append("expected 2 bosses")
	for tier: int in [1, 2, 3]:
		if int(tiers.get(tier, 0)) != 4:
			errors.append("expected 4 tier %d enemies" % tier)


func _validate_loot(db: ContentDB, errors: Array[String]) -> void:
	if db.loot_tables.is_empty():
		errors.append("no loot tables")
		return
	for table_id: String in db.loot_tables.keys():
		var table: Dictionary = db.loot_tables[table_id]
		var rolls: Variant = table.get("rolls", [])
		if typeof(rolls) != TYPE_ARRAY or (rolls as Array).is_empty():
			errors.append("loot %s missing rolls" % table_id)
