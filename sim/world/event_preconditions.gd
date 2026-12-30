class_name EventPreconditions
extends RefCounted

## Event availability from authored data. No hidden branches.


static func eligible(state: GameState, content: ContentDB, event: Dictionary) -> bool:
	var event_id: String = str(event.get("id", ""))
	var done: bool = bool(state.completed_events.get(event_id, false))
	if event_id.is_empty() or (done and not bool(event.get("repeatable", false))):
		return false
	var region_id: String = str(event.get("region_id", ""))
	var ok: bool = true
	ok = ok and (region_id == "" or WorldMath.region_unlocked(state, content, region_id))
	var realm_min: String = str(event.get("realm_min", ""))
	ok = (
		ok
		and (
			realm_min == "" or content.realm_order(state.realm_id) >= content.realm_order(realm_min)
		)
	)
	var karma_min: float = float(event.get("karma_min", content.world_float("karma_min", -100.0)))
	var karma_max: float = float(event.get("karma_max", content.world_float("karma_max", 100.0)))
	ok = ok and state.karma >= karma_min and state.karma <= karma_max
	var origin: String = str(event.get("origin", ""))
	ok = ok and (origin == "" or origin == state.origin_id)
	ok = ok and _flags_ok(state, event.get("flags_all", []), true)
	ok = ok and _flags_ok(state, event.get("flags_none", []), false)
	return ok


static func pick_for_region(state: GameState, content: ContentDB, region_id: String) -> Dictionary:
	var again: Dictionary = {}
	for event_id: String in content.region_events.get(region_id, []):
		var event: Dictionary = content.events.get(event_id, {})
		var seen: bool = bool(state.completed_events.get(event_id, false))
		if seen and not again.is_empty():
			continue
		if not eligible(state, content, event):
			continue
		# A repeatable event already seen waits until fresh ones run out.
		if seen:
			again = event
			continue
		return event
	return again


## Same answer as a non-empty pick_for_region, without choosing between events.
static func any_for_region(state: GameState, content: ContentDB, region_id: String) -> bool:
	for event_id: String in content.region_events.get(region_id, []):
		if eligible(state, content, content.events.get(event_id, {})):
			return true
	return false


static func _flags_ok(state: GameState, raw: Variant, want_present: bool) -> bool:
	if typeof(raw) != TYPE_ARRAY:
		return true
	var flags: Array = raw
	for flag_raw: Variant in flags:
		var flag: String = str(flag_raw)
		var present: bool = bool(state.flags.get(flag, false))
		if present != want_present:
			return false
	return true
