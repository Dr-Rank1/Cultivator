class_name TribulationPrep
extends RefCounted

## Requirement check, consumable loadout, and an honest success band.


static func block_key(state: GameState, content: ContentDB) -> String:
	if state.dead:
		return "ui.break_dead"
	if not state.life_started:
		return "ui.break_no_life"
	if not CultivationMath.at_major_gate(state, content):
		return "ui.tribulation_not_gate"
	return CultivationMath.major_gate_block_key(state, content)


static func pill_count(state: GameState) -> int:
	match state.realm_id:
		"qi_condensation":
			return state.foundation_pills
		"foundation":
			return state.core_pills
		"core_formation":
			return state.nascent_pills
		_:
			return 0


static func can_use_pill(state: GameState) -> bool:
	return pill_count(state) > 0


static func preview(state: GameState, content: ContentDB, loadout: Dictionary) -> Dictionary:
	var estimate: float = content.trib_float("preview_base", 0.42)
	estimate += state.dao_heart * content.trib_float("preview_dao_scale", 0.004)
	estimate += state.karma * content.trib_float("karma_check_scale", 0.002)
	estimate += float(state.tribulation_insight) * 0.01
	if bool(loadout.get("use_pill", false)) and can_use_pill(state):
		estimate += content.trib_float("preview_pill_bonus", 0.08)
	if bool(loadout.get("use_talisman", false)) and state.talismans > 0:
		estimate += content.trib_float("preview_talisman_bonus", 0.05)
	if bool(loadout.get("use_artifact", false)) and state.artifact_charges > 0:
		estimate += content.trib_float("preview_artifact_bonus", 0.05)
	if state.injured:
		estimate -= content.trib_float("injury_stat_penalty", 0.15)
	estimate = clampf(estimate, 0.15, 0.95)
	var band: float = content.trib_float("preview_band", 0.08)
	return {
		"estimate": estimate,
		"low": clampf(estimate - band, 0.05, 0.95),
		"high": clampf(estimate + band, 0.05, 0.99),
		"insight": state.tribulation_insight,
		"dao_heart": state.dao_heart,
		"karma": state.karma,
	}


static func build_prep(state: GameState, loadout: Dictionary, assist: bool) -> Dictionary:
	return {
		"dao_heart": state.dao_heart,
		"karma": state.karma,
		"insight": state.insight,
		"tribulation_insight": state.tribulation_insight,
		"injured": state.injured,
		"use_pill": bool(loadout.get("use_pill", false)) and can_use_pill(state),
		"use_talisman": bool(loadout.get("use_talisman", false)) and state.talismans > 0,
		"use_artifact": bool(loadout.get("use_artifact", false)) and state.artifact_charges > 0,
		"timing_assist": assist,
	}


static func spend(state: GameState, content: ContentDB, loadout: Dictionary) -> void:
	state.qi = maxf(state.qi - content.gate_qi(state.realm_id), 0.0)
	if bool(loadout.get("use_pill", false)):
		_spend_pill(state)
	if bool(loadout.get("use_talisman", false)) and state.talismans > 0:
		if not ItemBag.remove(state, "talisman", 1.0):
			if not ItemBag.remove(state, "ward_talisman", 1.0):
				state.talismans -= 1
	if bool(loadout.get("use_artifact", false)) and state.artifact_charges > 0:
		state.artifact_charges -= 1


static func _spend_pill(state: GameState) -> void:
	var gates: Dictionary = {
		"qi_condensation": ["foundation_pill", "foundation_pills"],
		"foundation": ["core_pill", "core_pills"],
		"core_formation": ["nascent_pill", "nascent_pills"],
	}
	if not gates.has(state.realm_id):
		return
	var item_id: String = gates[state.realm_id][0]
	var field: String = gates[state.realm_id][1]
	if not ItemBag.remove(state, item_id, 1.0) and int(state.get(field)) > 0:
		state.set(field, int(state.get(field)) - 1)
