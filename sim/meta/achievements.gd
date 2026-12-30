class_name Achievements
extends RefCounted

## Idempotent achievement unlocks from current state.


static func evaluate(state: GameState, content: ContentDB) -> Array[String]:
	var unlocked: Array[String] = []
	for ach_id: String in content.achievements.keys():
		if bool(state.achievements.get(ach_id, false)):
			continue
		var row: Dictionary = content.achievements[ach_id]
		if _met(state, content, row):
			state.achievements[ach_id] = true
			state.stones += float(row.get("stones", 0))
			unlocked.append(ach_id)
	return unlocked


## Records a deed that current state alone cannot show.
static func mark(state: GameState, flag: String) -> void:
	state.flags[flag] = true
	state.flags[flag + "_count"] = int(state.flags.get(flag + "_count", 0)) + 1


static func _met(state: GameState, content: ContentDB, row: Dictionary) -> bool:
	var kind: String = str(row.get("kind", ""))
	var need: String = str(row.get("need", ""))
	var met: bool = false
	match kind:
		"breath":
			met = state.breath_count >= int(need)
		"breakthrough":
			met = state.break_count >= int(need)
		"realm":
			met = content.realm_order(state.realm_id) >= content.realm_order(need)
		"bestiary":
			met = state.bestiary.size() >= int(need)
		"events":
			met = state.completed_events.size() >= int(need)
		"flag":
			met = bool(state.flags.get(need, false))
		"flag_count":
			met = _flag_count(state, need)
		"cave":
			met = state.cave_ranks.size() >= int(need)
		"sect":
			met = state.sect_id != ""
		"sect_rank":
			met = state.sect_rank >= int(need)
		"realm_clear":
			met = state.realm_tier_cleared >= int(need)
		"lives":
			met = state.lives_lived >= int(need)
		"dao":
			met = state.dao_nodes.size() >= int(need)
		_:
			met = _met_more(state, content, kind, need)
	return met


static func _flag_count(state: GameState, need: String) -> bool:
	var parts: PackedStringArray = need.split(":")
	if parts.size() != 2:
		return false
	return int(state.flags.get(parts[0] + "_count", 0)) >= int(parts[1])


static func _met_more(state: GameState, content: ContentDB, kind: String, need: String) -> bool:
	var met: bool = false
	match kind:
		"mandate":
			met = bool(state.flags.get("mandate_claimed", false))
		"insight":
			met = state.insight >= float(need)
		"stones":
			met = state.stones >= float(need)
		"herbs":
			met = ItemBag.count(state, "herbs") >= float(need)
		"karma":
			met = state.karma >= float(need)
		"dao_heart":
			met = state.dao_heart >= float(need)
		"alchemy":
			met = AlchemyMath.unlocked(state, content)
		"artifacts":
			met = state.owned_artifacts.size() >= int(need)
		"techniques":
			met = state.known_techniques.size() >= int(need)
		"age":
			met = state.age_years >= float(need)
		"garden":
			met = state.garden_plots.size() >= int(need)
		"cave_rank":
			met = int(state.cave_ranks.get(need, 0)) >= 1
		"wander":
			met = state.wander_on
		"region":
			met = WorldMath.region_unlocked(state, content, need)
		"codex":
			met = state.codex.size() >= int(need)
		"tutorial":
			met = state.tutorial_done
		"hints":
			met = state.hints_seen.size() >= int(need)
		"origins":
			met = state.unlocked_origins.size() >= int(need)
		_:
			met = false
	return met
