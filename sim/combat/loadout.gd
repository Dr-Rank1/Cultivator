class_name Loadout
extends RefCounted

## Known techniques and the 4 to 8 meridian slots carried into a duel.


static func starters(content: ContentDB) -> Array[String]:
	var ids: Array[String] = []
	for raw: Variant in content.drops.get("starters", ["basic_strike"]):
		ids.append(str(raw))
	return ids


static func slots(state: GameState, content: ContentDB) -> int:
	var realm: Dictionary = content.realms.get(state.realm_id, {})
	return int(realm.get("technique_slots", 4))


static func known(state: GameState, content: ContentDB) -> Array[String]:
	var ids: Array[String] = starters(content)
	for tech_id: String in state.known_techniques:
		if content.techniques.has(tech_id) and not ids.has(tech_id):
			ids.append(tech_id)
	return ids


## The techniques used in the next duel. An empty choice means automatic.
static func active(state: GameState, content: ContentDB) -> Array[String]:
	var owned: Array[String] = known(state, content)
	var cap: int = slots(state, content)
	var picked: Array[String] = []
	for tech_id: String in state.loadout:
		if owned.has(tech_id) and not picked.has(tech_id) and picked.size() < cap:
			picked.append(tech_id)
	if picked.is_empty():
		return _automatic(owned, content, cap)
	return picked


static func learn(state: GameState, content: ContentDB, tech_id: String) -> bool:
	if not content.techniques.has(tech_id) or known(state, content).has(tech_id):
		return false
	state.known_techniques.append(tech_id)
	if not state.loadout.is_empty() and state.loadout.size() < slots(state, content):
		state.loadout.append(tech_id)
	return true


## Grants the technique that comes with each realm reached so far.
static func grant_realm(state: GameState, content: ContentDB) -> void:
	var order: int = content.realm_order(state.realm_id)
	for realm_id: String in content.realms.keys():
		var realm: Dictionary = content.realms[realm_id]
		var tech_id: String = str(realm.get("starter_technique", ""))
		if tech_id != "" and content.realm_order(realm_id) <= order:
			learn(state, content, tech_id)


static func toggle(state: GameState, content: ContentDB, tech_id: String) -> SimResult:
	if not known(state, content).has(tech_id):
		return SimResult.fail("error.unknown_item")
	var picked: Array[String] = active(state, content)
	if picked.has(tech_id):
		if picked.size() <= 1:
			return SimResult.fail("error.loadout_last")
		picked.erase(tech_id)
	elif picked.size() >= slots(state, content):
		return SimResult.fail("error.loadout_full")
	else:
		picked.append(tech_id)
	state.loadout = picked
	return SimResult.success_data({"loadout": picked})


static func reset(state: GameState) -> SimResult:
	state.loadout = []
	return SimResult.success()


## Where a technique comes from, as {"kind": ..., "id": ...}.
static func source(content: ContentDB, tech_id: String) -> Dictionary:
	var tech: Dictionary = content.techniques.get(tech_id, {})
	var found: Dictionary = {}
	if starters(content).has(tech_id):
		found = {"kind": "start", "id": ""}
	elif str(tech.get("sect_id", "")) != "":
		found = {"kind": "sect", "id": str(tech["sect_id"])}
	else:
		for realm_id: String in content.realms.keys():
			if (
				str((content.realms[realm_id] as Dictionary).get("starter_technique", ""))
				== tech_id
			):
				found = {"kind": "realm", "id": realm_id}
		var table: Dictionary = content.drops.get("enemies", {})
		for enemy_id: String in table.keys():
			if str((table[enemy_id] as Dictionary).get("teach", "")) == tech_id:
				found = {"kind": "enemy", "id": enemy_id}
	return found


## Newest techniques first, one per element before any element repeats.
static func _automatic(owned: Array[String], content: ContentDB, cap: int) -> Array[String]:
	var ranked: Array[String] = owned.duplicate()
	ranked.reverse()
	var picked: Array[String] = []
	var seen: Dictionary = {}
	for tech_id: String in ranked:
		var element: String = str(
			(content.techniques.get(tech_id, {}) as Dictionary).get("element", "")
		)
		if picked.size() < cap and not seen.has(element):
			seen[element] = true
			picked.append(tech_id)
	for tech_id: String in ranked:
		if picked.size() < cap and not picked.has(tech_id):
			picked.append(tech_id)
	var ordered: Array[String] = []
	for element: String in CombatMath.ELEMENTS:
		for tech_id: String in picked:
			if (
				str((content.techniques.get(tech_id, {}) as Dictionary).get("element", ""))
				== element
			):
				ordered.append(tech_id)
	return ordered
