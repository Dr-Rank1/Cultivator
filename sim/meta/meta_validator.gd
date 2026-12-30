class_name MetaValidator
extends RefCounted

## Dao Tree, achievement, mandate, and tutorial content checks.


func validate(db: ContentDB, i18n_keys: Dictionary) -> Array[String]:
	var errors: Array[String] = []
	if not DaoTree.graph_ok(db):
		errors.append("dao tree graph invalid")
	if db.achievements.size() != 60:
		errors.append("expected 60 achievements")
	if db.mandates.size() < 3:
		errors.append("expected at least 3 mandates")
	if db.tutorial_steps.size() < 7:
		errors.append("expected 7 tutorial steps")
	for node_id: String in db.dao_nodes.keys():
		var row: Dictionary = db.dao_nodes[node_id]
		var name_key: String = str(row.get("name_key", ""))
		if name_key.is_empty() or not i18n_keys.has(name_key):
			errors.append("dao %s missing i18n" % node_id)
		if not row.has("pos"):
			errors.append("dao %s missing pos" % node_id)
		for effect: Dictionary in DaoInfo.effects(db, node_id):
			if not i18n_keys.has(str(effect["key"])):
				errors.append("dao %s missing %s" % [node_id, effect["key"]])
	for ach_id: String in db.achievements.keys():
		var ach: Dictionary = db.achievements[ach_id]
		var ach_key: String = str(ach.get("name_key", ""))
		if ach_key.is_empty() or not i18n_keys.has(ach_key):
			errors.append("achievement %s missing i18n" % ach_id)
	for mandate_id: String in db.mandates.keys():
		var mandate: Dictionary = db.mandates[mandate_id]
		var mandate_key: String = str(mandate.get("name_key", ""))
		if mandate_key.is_empty() or not i18n_keys.has(mandate_key):
			errors.append("mandate %s missing i18n" % mandate_id)
	return errors
