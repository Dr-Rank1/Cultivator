class_name ItemValidator
extends RefCounted

## Content checks for items, recipes, artifacts, and item tuning.


func validate(db: ContentDB, i18n_keys: Dictionary) -> Array[String]:
	var errors: Array[String] = []
	_tuning(db, errors)
	_items(db, i18n_keys, errors)
	_recipes(db, i18n_keys, errors)
	_artifacts(db, i18n_keys, errors)
	return errors


func _tuning(db: ContentDB, errors: Array[String]) -> void:
	var required: Array[String] = [
		"bag_capacity",
		"toxicity_per_pill",
		"toxicity_effect_floor",
		"toxicity_effect_scale",
		"toxicity_decay_per_hour",
		"toxicity_injury_threshold",
		"inlay_elem_bonus",
	]
	for key: String in required:
		if not db.item_tuning.has(key):
			errors.append("item tuning missing %s" % key)


func _items(db: ContentDB, i18n_keys: Dictionary, errors: Array[String]) -> void:
	if db.items.size() != 120:
		errors.append("expected 120 items")
	for item_id: String in db.items.keys():
		var item: Dictionary = db.items[item_id]
		var name_key: String = str(item.get("name_key", ""))
		if name_key.is_empty() or not i18n_keys.has(name_key):
			errors.append("item %s missing i18n %s" % [item_id, name_key])


func _recipes(db: ContentDB, i18n_keys: Dictionary, errors: Array[String]) -> void:
	if db.recipes.size() != 30:
		errors.append("expected 30 recipes")
	for recipe_id: String in db.recipes.keys():
		var recipe: Dictionary = db.recipes[recipe_id]
		var name_key: String = str(recipe.get("name_key", ""))
		if name_key.is_empty() or not i18n_keys.has(name_key):
			errors.append("recipe %s missing i18n %s" % [recipe_id, name_key])
		var output: String = str(recipe.get("output", ""))
		if not db.items.has(output):
			errors.append("recipe %s missing output %s" % [recipe_id, output])
		var cost_raw: Variant = recipe.get("cost", {})
		if typeof(cost_raw) != TYPE_DICTIONARY:
			errors.append("recipe %s missing cost" % recipe_id)
			continue
		var cost: Dictionary = cost_raw
		for item_id: String in cost.keys():
			if not db.items.has(item_id):
				errors.append("recipe %s missing item %s" % [recipe_id, item_id])


func _artifacts(db: ContentDB, i18n_keys: Dictionary, errors: Array[String]) -> void:
	if db.artifacts.size() != 40:
		errors.append("expected 40 artifacts")
	var slots: Dictionary = {}
	for artifact_id: String in db.artifacts.keys():
		var artifact: Dictionary = db.artifacts[artifact_id]
		var name_key: String = str(artifact.get("name_key", ""))
		if name_key.is_empty() or not i18n_keys.has(name_key):
			errors.append("artifact %s missing i18n %s" % [artifact_id, name_key])
		var slot: String = str(artifact.get("slot", ""))
		slots[slot] = int(slots.get(slot, 0)) + 1
		var rarity: String = str(artifact.get("rarity", ""))
		if not db.item_tuning.has("rarity_%s" % rarity):
			errors.append("artifact %s bad rarity" % artifact_id)
	for slot: String in ["weapon", "robe", "talisman", "ring"]:
		if int(slots.get(slot, 0)) < 1:
			errors.append("missing artifact slot %s" % slot)
