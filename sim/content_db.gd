class_name ContentDB
extends RefCounted

## Loads JSON content into typed dictionaries.

var tuning: Dictionary = {}
var realms: Dictionary = {}
var techniques: Dictionary = {}
var load_errors: Array[String] = []


func load_from_dir(root: String = "res://data") -> void:
	load_errors.clear()
	tuning = _read_json(root.path_join("tuning/core.json"))
	var realm_file: Dictionary = _read_json(root.path_join("realms.json"))
	realms = _index_by_id(realm_file.get("realms", []), "realms")
	var tech_file: Dictionary = _read_json(root.path_join("techniques.json"))
	techniques = _index_by_id(tech_file.get("techniques", []), "techniques")


func tuning_float(key: String, fallback: float) -> float:
	if tuning.has(key):
		return float(tuning[key])
	return fallback


func has_realm(realm_id: String) -> bool:
	return realms.has(realm_id)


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
