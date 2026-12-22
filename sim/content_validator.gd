class_name ContentValidator
extends RefCounted

## Checks schemas, unique ids, cross-references, i18n keys, and orphans.


func validate(db: ContentDB, i18n_keys: Dictionary) -> Array[String]:
	var errors: Array[String] = []
	errors.append_array(db.load_errors)
	_require_tuning(db, errors)
	_validate_realms(db, i18n_keys, errors)
	_validate_techniques(db, i18n_keys, errors)
	return errors


func _require_tuning(db: ContentDB, errors: Array[String]) -> void:
	var required: Array[String] = [
		"qi_base_per_second",
		"offline_cap_seconds",
		"tick_hz",
		"autosave_seconds",
	]
	for key: String in required:
		if not db.tuning.has(key):
			errors.append("tuning missing %s" % key)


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


func _validate_techniques(db: ContentDB, i18n_keys: Dictionary, errors: Array[String]) -> void:
	var used: Dictionary = {}
	for tech_id: String in db.techniques.keys():
		var tech: Dictionary = db.techniques[tech_id]
		var name_key: String = str(tech.get("name_key", ""))
		if name_key.is_empty() or not i18n_keys.has(name_key):
			errors.append("technique %s missing i18n %s" % [tech_id, name_key])
		var realm_id: String = str(tech.get("realm_id", ""))
		if not db.has_realm(realm_id):
			errors.append("technique %s references missing realm %s" % [tech_id, realm_id])
	for realm_id: String in db.realms.keys():
		var realm: Dictionary = db.realms[realm_id]
		var starter: String = str(realm.get("starter_technique", ""))
		if starter.is_empty():
			continue
		if not db.techniques.has(starter):
			errors.append("realm %s starter %s missing" % [realm_id, starter])
		used[starter] = true
	for tech_id: String in db.techniques.keys():
		if not used.has(tech_id):
			errors.append("orphaned technique %s" % tech_id)
