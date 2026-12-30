class_name CultivationMath
extends RefCounted

## Qi, lifespan, and breakthrough formulas. No nodes, no clocks.


static func root_mult(tier: String, content: ContentDB) -> float:
	match tier:
		"heavenly":
			return content.tuning_float("root_mult_heavenly", 2.0)
		"true":
			return content.tuning_float("root_mult_true", 1.5)
		"chaotic":
			return content.tuning_float("root_mult_chaotic", 0.7)
		_:
			return content.tuning_float("root_mult_mixed", 1.0)


static func qi_per_second(state: GameState, content: ContentDB) -> float:
	var base: float = content.tuning_float("qi_base_per_second", 1.0)
	var realm_mult: float = content.realm_qi_mult(state.realm_id)
	var raw: float = base * root_mult(state.root_tier, content) * realm_mult
	return ItemMods.from_state(state, content).total("qi_gain", raw)


static func injury_mult(state: GameState, content: ContentDB) -> float:
	if not state.injured:
		return 1.0
	return 1.0 - content.trib_float("injury_stat_penalty", 0.15)


static func stage_cost(state: GameState, content: ContentDB) -> float:
	if at_major_gate(state, content):
		return content.gate_qi(state.realm_id)
	return content.qi_needed(state.realm_id, state.stage_index)


static func at_major_gate(state: GameState, content: ContentDB) -> bool:
	return state.stage_index >= content.stage_count(state.realm_id)


static func breakthrough_block_key(state: GameState, content: ContentDB) -> String:
	if state.dead:
		return "ui.break_dead"
	if not state.life_started:
		return "ui.break_no_life"
	if at_major_gate(state, content):
		return major_gate_block_key(state, content)
	if state.qi < stage_cost(state, content):
		return "ui.break_need_qi"
	return ""


static func major_gate_block_key(state: GameState, content: ContentDB) -> String:
	if content.next_realm_id(state.realm_id) == "":
		return "ui.heaven_locked"
	if state.qi < content.gate_qi(state.realm_id):
		return "ui.break_need_qi"
	if not prerequisite_met(state, content):
		return "ui.tribulation_need_pill"
	return ""


static func prerequisite_met(state: GameState, content: ContentDB) -> bool:
	match state.realm_id:
		"body_tempering":
			return true
		"qi_condensation":
			return (
				state.foundation_pills > 0
				or state.insight >= content.trib_float("insight_foundation", 40.0)
			)
		"foundation":
			return state.core_pills > 0 or state.insight >= content.trib_float("insight_core", 80.0)
		"core_formation":
			return (
				state.nascent_pills > 0
				or state.insight >= content.trib_float("insight_nascent", 140.0)
			)
		_:
			return false


static func age_months_per_second(state: GameState, content: ContentDB, mode: String) -> float:
	var per_min: float = content.tuning_float("age_idle_months_per_min", 0.25)
	if mode == "seclusion":
		per_min = content.tuning_float("age_seclusion_months_per_min", 3.0)
		per_min *= 1.0 + DaoTree.bonus(state, content, "seclusion_age")
	elif mode == "active" and state.realm_id != "body_tempering":
		per_min = content.tuning_float("age_active_months_per_min", 1.0)
	else:
		per_min *= 1.0 + DaoTree.bonus(state, content, "idle_age")
	return per_min / 60.0


static func breath_error(phase: float, content: ContentDB) -> float:
	var period: float = content.tuning_float("breath_period_s", 2.4)
	var into: float = clampf(phase, 0.0, 1.0) * period
	return minf(into, period - into)


static func breath_grade(phase: float, content: ContentDB, extra_good: float = 0.0) -> String:
	var error: float = breath_error(phase, content)
	if error <= content.tuning_float("breath_perfect_s", 0.12):
		return "perfect"
	if error <= content.tuning_float("breath_good_s", 0.28) + extra_good:
		return "good"
	return "miss"


static func breath_bonus(grade: String, combo: int, content: ContentDB) -> float:
	var base: float = 0.0
	if grade == "perfect":
		base = content.tuning_float("breath_perfect_qi", 8.0)
	elif grade == "good":
		base = content.tuning_float("breath_good_qi", 3.0)
	if base <= 0.0:
		return 0.0
	var bonus: float = content.tuning_float("breath_combo_bonus", 0.01)
	return base * (1.0 + float(combo) * bonus)


static func seclusion_cap_seconds(state: GameState, content: ContentDB) -> float:
	var hours: float = content.tuning_float("seclusion_cap_hours", 8.0)
	if state.dao_seclusion_cap:
		hours = content.tuning_float("seclusion_cap_hours_dao", 24.0)
	return hours * 3600.0


static func seclusion_block_key(state: GameState, content: ContentDB) -> String:
	if state.dead:
		return "ui.break_dead"
	if not state.life_started:
		return "ui.break_no_life"
	if content.realm_order(state.realm_id) < 1:
		return "ui.seclusion_locked"
	if state.seclusion_remaining > 0.0:
		return "ui.seclusion_active"
	return ""
