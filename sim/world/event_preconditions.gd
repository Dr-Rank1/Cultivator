class_name EventPreconditions
extends RefCounted

## Event availability from authored data. No hidden branches.


static func eligible(state: GameState, content: ContentDB, event: Dictionary) -> bool:
	var ok: bool = not event.is_empty()
	var event_id: String = str(event.get("id", ""))
	ok = ok and not event_id.is_empty()
	var done: bool = bool(state.completed_events.get(event_id, false))
	ok = ok and (bool(event.get("repeatable", false)) or not done)
	var region_id: String = str(event.get("region_id", ""))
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
	for event_id: String in content.event_order:
		var event: Dictionary = content.events.get(event_id, {})
		if str(event.get("region_id", "")) != region_id:
			continue
		if not eligible(state, content, event):
			continue
		# A repeatable event already seen waits until fresh ones run out.
		if bool(state.completed_events.get(event_id, false)):
			if again.is_empty():
				again = event
			continue
		return event
	return again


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
