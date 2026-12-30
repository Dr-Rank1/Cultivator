class_name MetaPersist
extends RefCounted

## Save and load reincarnation, Dao Tree, achievements, mandates, and tutorial.


static func write(state: GameState) -> Dictionary:
	return {
		"dao_nodes": state.dao_nodes.duplicate(),
		"achievements": state.achievements.duplicate(true),
		"last_life": state.last_life.duplicate(true),
		"mandates": state.mandates.duplicate(true),
		"tutorial_step": state.tutorial_step,
		"tutorial_done": state.tutorial_done,
		"hints_seen": state.hints_seen.duplicate(true),
		"lives_lived": state.lives_lived,
		"codex": state.codex.duplicate(true),
		"dao_hp_bonus": state.dao_hp_bonus,
		"dao_atk_bonus": state.dao_atk_bonus,
		"mandate_tz": state.mandate_tz,
		"breath_count": state.breath_count,
		"break_count": state.break_count,
		"unlocked_origins": state.unlocked_origins.duplicate(),
		"honors": state.honors.duplicate(true),
	}


static func read(state: GameState, data: Dictionary) -> void:
	state.dao_nodes = _strings(data.get("dao_nodes", []))
	state.achievements = _dict(data.get("achievements", {}))
	state.last_life = _dict(data.get("last_life", {}))
	state.mandates = _dict(data.get("mandates", {}))
	state.tutorial_step = int(data.get("tutorial_step", 0))
	state.tutorial_done = bool(data.get("tutorial_done", false))
	state.hints_seen = _dict(data.get("hints_seen", {}))
	state.lives_lived = int(data.get("lives_lived", 0))
	state.codex = _dict(data.get("codex", {}))
	state.dao_hp_bonus = float(data.get("dao_hp_bonus", 0.0))
	state.dao_atk_bonus = float(data.get("dao_atk_bonus", 0.0))
	state.mandate_tz = int(data.get("mandate_tz", 0))
	state.breath_count = int(data.get("breath_count", 0))
	state.break_count = int(data.get("break_count", 0))
	state.unlocked_origins = _strings(data.get("unlocked_origins", []))
	state.honors = _dict(data.get("honors", {}))


static func copy_meta(from_state: GameState, to_state: GameState) -> void:
	to_state.dao_insight = from_state.dao_insight
	to_state.dao_nodes = from_state.dao_nodes.duplicate()
	to_state.achievements = from_state.achievements.duplicate(true)
	to_state.bestiary = from_state.bestiary.duplicate(true)
	to_state.codex = from_state.codex.duplicate(true)
	to_state.lives_lived = from_state.lives_lived
	to_state.tutorial_done = from_state.tutorial_done
	to_state.hints_seen = from_state.hints_seen.duplicate(true)
	to_state.mandates = from_state.mandates.duplicate(true)
	to_state.mandate_tz = from_state.mandate_tz
	to_state.unlocked_origins = from_state.unlocked_origins.duplicate()
	to_state.last_life = from_state.last_life.duplicate(true)
	to_state.realm_tier_cleared = from_state.realm_tier_cleared
	to_state.flags = from_state.flags.duplicate(true)
	to_state.honors = from_state.honors.duplicate(true)


static func _dict(raw: Variant) -> Dictionary:
	if typeof(raw) != TYPE_DICTIONARY:
		return {}
	return (raw as Dictionary).duplicate(true)


static func _strings(raw: Variant) -> Array[String]:
	var values: Array[String] = []
	if typeof(raw) != TYPE_ARRAY:
		return values
	for item: Variant in raw:
		values.append(str(item))
	return values
