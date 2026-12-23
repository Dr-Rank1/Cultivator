class_name BotEvents
extends RefCounted

## Applies the first legal dialogue choice through EventAPI, then finishes the event.


static func resolve(sim: GameSim, content: ContentDB, event_id: String, path: String) -> void:
	var api: EventAPI = EventAPI.new(sim.state, content)
	var text: String = FileAccess.get_file_as_string(path)
	var lines: PackedStringArray = text.split("\n")
	var in_choice: bool = false
	var applied: bool = false
	for raw: String in lines:
		var line: String = raw.strip_edges()
		if line.begins_with("- "):
			if applied:
				break
			in_choice = true
			continue
		if not in_choice:
			continue
		if line.begins_with("$>"):
			_apply(api, line.substr(2).strip_edges())
			applied = true
		elif line.begins_with("=>"):
			break
	if sim.state.pending_fight == "":
		sim.apply_command(SimCommand.new("finish_event", {"event_id": event_id}))


static func _apply(api: EventAPI, call_text: String) -> void:
	var open_at: int = call_text.find("(")
	if open_at <= 0 or not call_text.ends_with(")"):
		return
	var method: String = call_text.substr(0, open_at)
	var inner: String = call_text.substr(open_at + 1, call_text.length() - open_at - 2)
	var parts: PackedStringArray = inner.split(",")
	match method:
		"give_item":
			if parts.size() >= 2:
				api.give_item(_unquote(parts[0]), float(parts[1].strip_edges()))
		"add_karma":
			if parts.size() >= 1:
				api.add_karma(float(parts[0].strip_edges()))
		"add_dao_heart":
			if parts.size() >= 1:
				api.add_dao_heart(float(parts[0].strip_edges()))
		"set_flag":
			if parts.size() >= 1:
				api.set_flag(_unquote(parts[0]))
		"teach_technique":
			if parts.size() >= 1:
				api.teach_technique(_unquote(parts[0]))
		"add_years":
			if parts.size() >= 1:
				api.add_years(float(parts[0].strip_edges()))
		"add_insight":
			if parts.size() >= 1:
				api.add_insight(float(parts[0].strip_edges()))
		"start_fight":
			if parts.size() >= 1:
				api.start_fight(_unquote(parts[0]))


static func _unquote(raw: String) -> String:
	return raw.strip_edges().trim_prefix('"').trim_suffix('"')
