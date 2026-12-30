class_name TutorialFlow
extends RefCounted

## Scripted first minutes, then one-shot hints.


static func current_key(state: GameState, content: ContentDB) -> String:
	if state.tutorial_done:
		return ""
	var steps: Array = content.tutorial_steps
	if state.tutorial_step < 0 or state.tutorial_step >= steps.size():
		return ""
	var row: Variant = steps[state.tutorial_step]
	if typeof(row) != TYPE_DICTIONARY:
		return ""
	return str((row as Dictionary).get("text_key", ""))


static func advance(state: GameState, content: ContentDB, step_id: String) -> void:
	if state.tutorial_done:
		return
	if step_id == "rain":
		# Facing the storm ends the lesson even if an earlier beat was missed.
		state.tutorial_step = content.tutorial_steps.size()
		state.tutorial_done = true
		return
	var steps: Array = content.tutorial_steps
	if state.tutorial_step >= steps.size():
		state.tutorial_done = true
		return
	var row: Variant = steps[state.tutorial_step]
	if typeof(row) != TYPE_DICTIONARY:
		return
	if str((row as Dictionary).get("id", "")) != step_id:
		return
	state.tutorial_step += 1
	if state.tutorial_step >= steps.size():
		state.tutorial_done = true


static func skip(state: GameState) -> void:
	state.tutorial_done = true
	state.tutorial_step = 99


static func hint(state: GameState, content: ContentDB, hint_id: String) -> String:
	if not state.tutorial_done:
		return ""
	if bool(state.hints_seen.get(hint_id, false)):
		return ""
	for row_raw: Variant in content.tutorial_hints:
		if typeof(row_raw) != TYPE_DICTIONARY:
			continue
		var row: Dictionary = row_raw
		if str(row.get("id", "")) == hint_id:
			state.hints_seen[hint_id] = true
			return str(row.get("text_key", ""))
	return ""


## First unseen hint whose unlock condition holds.
static func due_hint(state: GameState, content: ContentDB) -> String:
	if not state.tutorial_done or not state.life_started or state.dead:
		return ""
	for row: Dictionary in content.tutorial_hints:
		var hint_id: String = str(row.get("id", ""))
		if bool(state.hints_seen.get(hint_id, false)):
			continue
		if content.realm_order(state.realm_id) < int(row.get("realm_order", 0)):
			continue
		if state.dao_insight < float(row.get("dao_insight", 0.0)):
			continue
		return hint_id
	return ""
