class_name Mandates
extends RefCounted

## Three daily tasks. Reset at local midnight. No streaks and no penalties.


static func day_key(unix_seconds: float, tz_offset_seconds: int) -> String:
	var local: int = int(floor(unix_seconds)) + tz_offset_seconds
	var day: int = int(floor(float(local) / 86400.0))
	return str(day)


static func refresh(state: GameState, content: ContentDB, unix_seconds: float, tz: int) -> void:
	state.mandate_tz = tz
	var today: String = day_key(unix_seconds, tz)
	var current: String = str(state.mandates.get("day", ""))
	if current == today and typeof(state.mandates.get("ids", [])) == TYPE_ARRAY:
		return
	if current != "" and int(today) < int(current):
		return
	var ids: Array[String] = _pick(content, today)
	state.mandates = {"day": today, "ids": ids, "progress": {}, "claimed": {}}


static func note(state: GameState, kind: String, amount: float = 1.0) -> void:
	var progress: Dictionary = state.mandates.get("progress", {})
	progress[kind] = float(progress.get(kind, 0.0)) + amount
	state.mandates["progress"] = progress


static func claim(state: GameState, content: ContentDB, mandate_id: String) -> SimResult:
	var ids: Variant = state.mandates.get("ids", [])
	if typeof(ids) != TYPE_ARRAY or not (ids as Array).has(mandate_id):
		return SimResult.fail("error.mandate_none")
	var claimed: Dictionary = state.mandates.get("claimed", {})
	if bool(claimed.get(mandate_id, false)):
		return SimResult.fail("error.mandate_claimed")
	var row: Dictionary = content.mandates.get(mandate_id, {})
	var kind: String = str(row.get("kind", ""))
	var progress: Dictionary = state.mandates.get("progress", {})
	if float(progress.get(kind, 0.0)) + 0.0001 < float(row.get("need", 1)):
		return SimResult.fail("error.mandate_progress")
	claimed[mandate_id] = true
	state.mandates["claimed"] = claimed
	state.stones += float(row.get("stones", 0))
	state.flags["mandate_claimed"] = true
	state.honors["marks"] = int(state.honors.get("marks", 0)) + 1
	return SimResult.success()


static func progress(state: GameState, content: ContentDB, mandate_id: String) -> Dictionary:
	var row: Dictionary = content.mandates.get(mandate_id, {})
	var need: float = float(row.get("need", 1))
	var counts: Dictionary = state.mandates.get("progress", {})
	var done: float = float(counts.get(str(row.get("kind", "")), 0.0))
	var claims: Dictionary = state.mandates.get("claimed", {})
	var claimed: bool = bool(claims.get(mandate_id, false))
	var met: bool = done + 0.0001 >= need
	return {
		"done": need if met else floorf(done),
		"need": need,
		"claimed": claimed,
		"ready": met and not claimed,
	}


static func _pick(content: ContentDB, day: String) -> Array[String]:
	var pool: Array[String] = []
	for mandate_id: String in content.mandates.keys():
		pool.append(mandate_id)
	pool.sort()
	var rng: SimRng = SimRng.new(int(day) + 17)
	rng.shuffle(pool)
	var picks: Array[String] = []
	var want: int = int(content.meta_tuning.get("mandate_count", 3))
	for mandate_id: String in pool:
		picks.append(mandate_id)
		if picks.size() >= want:
			break
	return picks
