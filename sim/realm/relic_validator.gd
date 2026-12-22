class_name RelicValidator
extends RefCounted

## Content and cap checks for Secret Realm relics.


func validate(db: ContentDB, i18n_keys: Dictionary) -> Array[String]:
	var errors: Array[String] = []
	if db.relics.size() != 40:
		errors.append("expected 40 relics")
	var elements: Dictionary = {}
	for relic_id: String in db.relics.keys():
		var row: Dictionary = db.relics[relic_id]
		var name_key: String = str(row.get("name_key", ""))
		if name_key.is_empty() or not i18n_keys.has(name_key):
			errors.append("relic %s missing i18n %s" % [relic_id, name_key])
		var element: String = str(row.get("element", ""))
		elements[element] = int(elements.get(element, 0)) + 1
		var tags: Variant = row.get("tags", [])
		if typeof(tags) != TYPE_ARRAY or (tags as Array).is_empty():
			errors.append("relic %s missing tags" % relic_id)
	for need: String in ["wood", "fire", "earth", "metal", "water", "neutral"]:
		if int(elements.get(need, 0)) <= 0:
			errors.append("relics missing element %s" % need)
	for key: String in ["floors_min", "floors_max", "damage_cap", "cooldown_floor", "taken_floor"]:
		if not db.secret_tuning.has(key):
			errors.append("secret tuning missing %s" % key)
	errors.append_array(_caps(db))
	return errors


func _caps(db: ContentDB) -> Array[String]:
	var errors: Array[String] = []
	var state: GameState = GameState.new()
	state.root_primary = "wood"
	var ids: Array[String] = []
	for relic_id: String in db.relics.keys():
		ids.append(relic_id)
	state.realm_run = {"relics": ids}
	var totals: Dictionary = RelicStack.totals(state, db)
	if float(totals.get("atk", 1.0)) > float(db.secret_tuning.get("damage_cap", 2.2)) + 0.0001:
		errors.append("relic damage cap broken")
	if float(totals.get("cooldown", 1.0)) < float(db.secret_tuning.get("cooldown_floor", 0.55)):
		errors.append("relic cooldown floor broken")
	if float(totals.get("taken", 1.0)) < float(db.secret_tuning.get("taken_floor", 0.35)):
		errors.append("relic immunity floor broken")
	if float(totals.get("heal", 0.0)) > 0.35:
		errors.append("relic heal loop cap broken")
	return errors
