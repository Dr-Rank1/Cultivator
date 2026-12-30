class_name Codex
extends RefCounted

## Collection across lives, with one-time milestone rewards per category.


static func categories(content: ContentDB) -> Array:
	return (content.honors.get("codex", {}) as Dictionary).get("categories", [])


static func steps(content: ContentDB) -> Array:
	return (content.honors.get("codex", {}) as Dictionary).get("steps", [])


static func reward(content: ContentDB, step: int) -> Dictionary:
	var table: Dictionary = (content.honors.get("codex", {}) as Dictionary).get("rewards", {})
	return table.get(str(step), {})


static func record(state: GameState, content: ContentDB) -> void:
	var seen: Dictionary = Honors.part(state, "seen")
	for tech_id: String in Loadout.known(state, content):
		seen["techniques:" + tech_id] = true
	for item_id: String in state.inventory:
		if str((content.items.get(item_id, {}) as Dictionary).get("kind", "")) == "herb":
			seen["herbs:" + item_id] = true
	for inst: Dictionary in state.owned_artifacts:
		seen["artifacts:" + str(inst.get("def_id", ""))] = true


static func entries(content: ContentDB, category: String) -> Array:
	var ids: Array = []
	match category:
		"techniques":
			ids = content.techniques.keys()
		"enemies":
			ids = content.enemies.keys()
		"artifacts":
			ids = content.artifacts.keys()
		"events":
			ids = content.event_order.duplicate()
		"herbs":
			for item_id: String in content.items:
				if str(content.items[item_id].get("kind", "")) == "herb":
					ids.append(item_id)
	return ids


static func found(state: GameState, category: String, id: String) -> bool:
	match category:
		"enemies":
			return state.bestiary.has(id)
		"events":
			return state.codex.has(id) or state.completed_events.has(id)
		"techniques":
			if state.known_techniques.has(id):
				return true
		"herbs":
			if state.inventory.has(id):
				return true
	return Honors.part(state, "seen").has(category + ":" + id)


static func count(state: GameState, content: ContentDB, category: String) -> int:
	var total: int = 0
	for id: String in entries(content, category):
		if found(state, category, id):
			total += 1
	return total


static func status(
	state: GameState, content: ContentDB, category: String, step: int, have: int = -1
) -> String:
	if Honors.part(state, "codex").has("%s:%d" % [category, step]):
		return "claimed"
	var got: int = have if have >= 0 else count(state, content, category)
	var total: int = entries(content, category).size()
	return "ready" if total > 0 and got * 100 >= total * step else "locked"


static func claim(state: GameState, content: ContentDB, category: String, step: int) -> SimResult:
	if not categories(content).has(category) or reward(content, step).is_empty():
		return SimResult.fail("error.unknown_command")
	if status(state, content, category, step) != "ready":
		return SimResult.fail("error.not_ready")
	Honors.part(state, "codex")["%s:%d" % [category, step]] = true
	return Honors.grant(state, reward(content, step))
