class_name WorldMath
extends RefCounted

## Region unlocks, cooldowns, and node costs from data.


static func region_unlocked(state: GameState, content: ContentDB, region_id: String) -> bool:
	var region: Dictionary = content.region(region_id)
	if region.is_empty():
		return false
	var realm_id: String = str(region.get("unlock_realm", "body_tempering"))
	if content.realm_order(state.realm_id) < content.realm_order(realm_id):
		return false
	var flag: String = str(region.get("unlock_flag", ""))
	if flag != "" and not bool(state.flags.get(flag, false)):
		return false
	return true


static func node_record(content: ContentDB, node_id: String) -> Dictionary:
	return content.nodes.get(node_id, {})


static func cooldown_s(content: ContentDB, kind: String) -> float:
	return content.world_float("cooldown_%s_s" % kind, 20.0)


static func years_cost(content: ContentDB, kind: String) -> float:
	return content.world_float("years_%s" % kind, 0.01)


static func remaining_years(state: GameState) -> float:
	return state.lifespan_years - state.age_years


static func on_cooldown(state: GameState, node_id: String) -> bool:
	return float(state.node_ready_at.get(node_id, 0.0)) > state.game_seconds


static func can_afford_years(state: GameState, content: ContentDB, kind: String) -> bool:
	return remaining_years(state) > years_cost(content, kind)


static func block_key(state: GameState, content: ContentDB, node_id: String) -> String:
	var key: String = ""
	var node: Dictionary = node_record(content, node_id)
	var region_id: String = str(node.get("region_id", ""))
	if not state.life_started or state.dead:
		key = "ui.break_no_life"
	elif node.is_empty():
		key = "error.unknown_node"
	elif not region_unlocked(state, content, region_id):
		key = "ui.region_locked"
	elif on_cooldown(state, node_id):
		key = "ui.node_cooldown"
	elif not can_afford_years(state, content, str(node.get("kind", "hunt"))):
		key = "ui.node_no_years"
	elif (
		str(node.get("kind", "")) == "event"
		and EventPreconditions.pick_for_region(state, content, region_id).is_empty()
	):
		key = "ui.event_none"
	return key


static func mark_cooldown(state: GameState, content: ContentDB, node_id: String) -> void:
	var node: Dictionary = node_record(content, node_id)
	var kind: String = str(node.get("kind", "hunt"))
	state.node_ready_at[node_id] = state.game_seconds + cooldown_s(content, kind)
	state.age_years += years_cost(content, kind)
	if state.age_years >= state.lifespan_years:
		state.dead = true
