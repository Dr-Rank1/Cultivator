class_name EventInfo
extends RefCounted

## What an event choice will do, and what it did.

const KINDS: Dictionary = {
	"add_karma": "karma",
	"add_dao_heart": "dao_heart",
	"add_insight": "insight",
	"add_years": "years",
	"start_fight": "fight",
	"teach_technique": "technique",
	"give_item": "item",
}
const WATCHED: Dictionary = {
	"karma": "karma",
	"dao_heart": "dao_heart",
	"insight": "insight",
	"years": "lifespan_years",
}


## Effects along the path from `from` until the next choice. Each is {kind, id, amount}.
static func ahead(lines: Dictionary, from: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var at: String = from.get_slice("|", 0).get_slice("@", from.get_slice("|", 0).count("@"))
	for _i: int in lines.size():
		if not lines.has(at):
			break
		var line: Dictionary = lines[at]
		var type: String = str(line.get("type", ""))
		if type == "response" or type == "condition":
			break
		if type == "mutation":
			for token: Dictionary in line.get("mutation", {}).get("expression", []):
				var effect: Dictionary = _effect(token)
				if not effect.is_empty():
					out.append(effect)
		at = str(line.get("next_id", ""))
	return out


static func _effect(token: Dictionary) -> Dictionary:
	var kind: String = str(KINDS.get(str(token.get("function", "")), ""))
	if kind == "":
		return {}
	var out: Dictionary = {"kind": kind, "id": "", "amount": 0.0}
	for arg: Array in token.get("value", []):
		for part: Dictionary in arg:
			var value: Variant = part.get("value")
			if value is String:
				out["id"] = value
			elif value is float or value is int:
				out["amount"] = float(value)
	return out


static func snapshot(state: GameState) -> Dictionary:
	var out: Dictionary = {"known": state.known_techniques.duplicate()}
	for kind: String in WATCHED:
		out[kind] = float(state.get(WATCHED[kind]))
	return out


## What changed since a snapshot.
static func changes(before: Dictionary, api: EventAPI) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var state: GameState = api.state
	for kind: String in WATCHED:
		var moved: float = float(state.get(WATCHED[kind])) - float(before[kind])
		if absf(moved) > 0.001:
			out.append({"kind": kind, "id": "", "amount": moved})
	if api.last_item != "":
		out.append({"kind": "item", "id": api.last_item, "amount": api.last_amount})
	for id: String in state.known_techniques:
		if not (before["known"] as Array).has(id):
			out.append({"kind": "technique", "id": id, "amount": 0.0})
	if api.pending_fight != "":
		out.append({"kind": "fight", "id": api.pending_fight, "amount": 0.0})
	return out


static func good(effect: Dictionary) -> bool:
	return str(effect["kind"]) != "fight" and float(effect["amount"]) >= 0.0


static func region(content: ContentDB, event_id: String) -> String:
	return str((content.events.get(event_id, {}) as Dictionary).get("region_id", ""))
