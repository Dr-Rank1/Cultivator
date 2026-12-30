class_name I18nCatalog
extends RefCounted

## Loads strings.csv and detects missing keys.

var keys: Dictionary = {}
var load_error: String = ""


func load_csv(path: String = "res://i18n/strings.csv") -> void:
	keys.clear()
	load_error = ""
	if not FileAccess.file_exists(path):
		load_error = "missing %s" % path
		return
	var file: FileAccess = FileAccess.open(path, FileAccess.READ)
	if file == null:
		load_error = "cannot read %s" % path
		return
	var header_seen: bool = false
	while not file.eof_reached():
		var line: String = file.get_line().strip_edges()
		if line.is_empty():
			continue
		if not header_seen:
			header_seen = true
			continue
		var comma: int = line.find(",")
		if comma <= 0:
			continue
		var key: String = line.substr(0, comma).strip_edges()
		var value: String = line.substr(comma + 1).strip_edges()
		if value.length() >= 2 and value.begins_with('"') and value.ends_with('"'):
			value = value.substr(1, value.length() - 2).replace('""', '"')
		keys[key] = value


func has_key(key: String) -> bool:
	return keys.has(key)


func text(key: String) -> String:
	if keys.has(key):
		return str(keys[key])
	return key


func missing_from(required: Array[String]) -> Array[String]:
	var missing: Array[String] = []
	for key: String in required:
		if not keys.has(key):
			missing.append(key)
	return missing
