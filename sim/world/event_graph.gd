class_name EventGraph
extends RefCounted

## Parses .dialogue text for cues, jumps, whitelist mutations, and i18n ids.

const MUTATION: String = "$>"


static func validate_file(path: String, i18n_keys: Dictionary) -> Array[String]:
	var errors: Array[String] = []
	if not FileAccess.file_exists(path):
		errors.append("missing dialogue %s" % path)
		return errors
	var file: FileAccess = FileAccess.open(path, FileAccess.READ)
	if file == null:
		errors.append("cannot read %s" % path)
		return errors
	return validate_text(file.get_as_text(), path, i18n_keys)


static func validate_text(text: String, label: String, i18n_keys: Dictionary) -> Array[String]:
	var errors: Array[String] = []
	var cues: Dictionary = {}
	var jumps: Array[String] = []
	var current: String = ""
	var lines: PackedStringArray = text.split("\n")
	for raw: String in lines:
		var line: String = raw.strip_edges()
		if line.is_empty() or line.begins_with("#"):
			continue
		if line.begins_with("using "):
			errors.append("%s uses autoload state" % label)
		if line.begins_with("~ "):
			current = line.substr(2).strip_edges()
			cues[current] = true
			continue
		_check_ids(line, label, i18n_keys, errors)
		if line.begins_with(MUTATION) or line.contains(MUTATION):
			_check_mutation(line, label, errors)
		var jump: String = _jump_target(line)
		if jump != "":
			jumps.append(jump)
		if line.begins_with("- ") and jump == "" and not line.ends_with("\\"):
			pass
	if not cues.has("start"):
		errors.append("%s missing start cue" % label)
	for jump: String in jumps:
		if jump != "END" and jump != "END!" and not cues.has(jump):
			errors.append("%s jump to missing cue %s" % [label, jump])
	_check_choices_lead(text, label, errors)
	return errors


static func _check_ids(
	line: String, label: String, i18n_keys: Dictionary, errors: Array[String]
) -> void:
	var marker: int = line.find("[ID:")
	if marker < 0:
		if line.begins_with("- ") or line.contains(": "):
			errors.append("%s line missing ID: %s" % [label, line])
		return
	var end: int = line.find("]", marker)
	if end < 0:
		errors.append("%s broken ID on %s" % [label, line])
		return
	var key: String = line.substr(marker + 4, end - marker - 4)
	if not i18n_keys.has(key):
		errors.append("%s missing i18n %s" % [label, key])


static func _check_mutation(line: String, label: String, errors: Array[String]) -> void:
	var start: int = line.find(MUTATION)
	var body: String = line.substr(start + MUTATION.length()).strip_edges()
	var open: int = body.find("(")
	if open <= 0 or not body.ends_with(")"):
		errors.append("%s mutation is not a call: %s" % [label, body])
		return
	var method: String = body.substr(0, open).strip_edges()
	if method.contains(".") or not EventAPI.METHODS.has(method):
		errors.append("%s mutation not whitelisted: %s" % [label, method])


static func _jump_target(line: String) -> String:
	var marker: int = line.find("=>")
	if marker < 0:
		return ""
	return line.substr(marker + 2).strip_edges()


static func _check_choices_lead(text: String, label: String, errors: Array[String]) -> void:
	var lines: PackedStringArray = text.split("\n")
	for i: int in lines.size():
		var line: String = lines[i].strip_edges()
		if not line.begins_with("- "):
			continue
		if line.find("=>") >= 0:
			continue
		var found: bool = false
		for j: int in range(i + 1, lines.size()):
			var nxt: String = lines[j]
			if nxt.strip_edges().is_empty():
				continue
			if nxt.begins_with("\t") or nxt.begins_with("    "):
				found = true
				break
			break
		if not found:
			errors.append("%s choice leads nowhere: %s" % [label, line])
