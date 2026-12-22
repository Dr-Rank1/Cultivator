class_name CaveSectValidator
extends RefCounted

## Content checks for cave buildings, sects, missions, shop, and rivals.


func validate(db: ContentDB, i18n_keys: Dictionary) -> Array[String]:
	var errors: Array[String] = []
	_cave(db, i18n_keys, errors)
	_sects(db, i18n_keys, errors)
	return errors


func _cave(db: ContentDB, i18n_keys: Dictionary, errors: Array[String]) -> void:
	if db.cave_buildings.size() != 5:
		errors.append("expected 5 cave buildings")
	for key: String in ["queue_cap", "spirit_array_qi_per_rank", "herb_grow_minutes"]:
		if not db.cave_tuning.has(key):
			errors.append("cave tuning missing %s" % key)
	for building_id: String in db.cave_buildings.keys():
		var row: Dictionary = db.cave_buildings[building_id]
		var name_key: String = str(row.get("name_key", ""))
		if name_key.is_empty() or not i18n_keys.has(name_key):
			errors.append("building %s missing i18n %s" % [building_id, name_key])
		var ranks: Variant = row.get("ranks", [])
		if typeof(ranks) != TYPE_ARRAY or (ranks as Array).is_empty():
			errors.append("building %s missing ranks" % building_id)


func _sects(db: ContentDB, i18n_keys: Dictionary, errors: Array[String]) -> void:
	if db.sects.size() != 3:
		errors.append("expected 3 sects")
	var missions: Dictionary = {}
	var shop: Dictionary = {}
	var techs: Dictionary = {}
	for sect_id: String in db.sects.keys():
		var sect: Dictionary = db.sects[sect_id]
		for key: String in ["name_key", "master_key", "blurb_key", "perk_key", "cost_key"]:
			var text_key: String = str(sect.get(key, ""))
			if text_key.is_empty() or not i18n_keys.has(text_key):
				errors.append("sect %s missing i18n %s" % [sect_id, text_key])
		var rival_id: String = str(sect.get("rival_id", ""))
		if not db.enemies.has(rival_id):
			errors.append("sect %s missing rival %s" % [sect_id, rival_id])
		missions[sect_id] = 0
		shop[sect_id] = 0
		techs[sect_id] = 0
	for mission_id: String in db.sect_missions.keys():
		var mission: Dictionary = db.sect_missions[mission_id]
		var sect_id: String = str(mission.get("sect_id", ""))
		missions[sect_id] = int(missions.get(sect_id, 0)) + 1
		var name_key: String = str(mission.get("name_key", ""))
		if name_key.is_empty() or not i18n_keys.has(name_key):
			errors.append("mission %s missing i18n %s" % [mission_id, name_key])
	for shop_id: String in db.sect_shop.keys():
		var item: Dictionary = db.sect_shop[shop_id]
		var sect_id: String = str(item.get("sect_id", ""))
		shop[sect_id] = int(shop.get(sect_id, 0)) + 1
		var name_key: String = str(item.get("name_key", ""))
		if name_key.is_empty() or not i18n_keys.has(name_key):
			errors.append("shop %s missing i18n %s" % [shop_id, name_key])
		if not db.items.has(str(item.get("item_id", ""))):
			errors.append("shop %s missing item" % shop_id)
	for tech_id: String in db.techniques.keys():
		var tech: Dictionary = db.techniques[tech_id]
		var sect_id: String = str(tech.get("sect_id", ""))
		if sect_id != "":
			techs[sect_id] = int(techs.get(sect_id, 0)) + 1
	for sect_id: String in db.sects.keys():
		if int(missions.get(sect_id, 0)) != 12:
			errors.append("sect %s needs 12 missions" % sect_id)
		if int(shop.get(sect_id, 0)) != 8:
			errors.append("sect %s needs 8 shop items" % sect_id)
		if int(techs.get(sect_id, 0)) != 6:
			errors.append("sect %s needs 6 techniques" % sect_id)
