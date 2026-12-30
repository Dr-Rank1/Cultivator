class_name TribulationMath
extends RefCounted

## Guard windows, Heart Demon checks, absorption, and score. No nodes.


static func guard_window(prep: Dictionary, content: ContentDB) -> int:
	var window: int = content.trib_int("guard_window_base", 8)
	var dao: float = float(prep.get("dao_heart", 50.0))
	var step: int = maxi(content.trib_int("guard_window_dao_step", 25), 1)
	window += int(floor(dao / float(step)))
	if bool(prep.get("use_talisman", false)):
		window += content.trib_int("guard_window_talisman", 2)
	if bool(prep.get("use_artifact", false)):
		window += content.trib_int("guard_window_artifact", 2)
	var insight: int = int(prep.get("tribulation_insight", 0))
	window += floori(float(insight) / maxf(content.trib_float("guard_window_insight_step", 5), 1))
	if bool(prep.get("timing_assist", false)):
		window += content.trib_int("tribulation_assist_bonus", 2)
	return maxi(window, 1)


static func heart_chance(dao_heart: float, karma: float, bonus: float, content: ContentDB) -> float:
	var raw: float = (
		content.trib_float("heart_check_base", 0.35)
		+ dao_heart * 0.01
		+ karma * content.trib_float("karma_check_scale", 0.002)
		+ bonus
	)
	return clampf(
		raw,
		content.trib_float("heart_check_min", 0.15),
		content.trib_float("heart_check_max", 0.90)
	)


static func choice_bonus(choice: Dictionary, karma: float) -> float:
	var sign_needed: int = int(choice.get("karma_sign", 0))
	if sign_needed == 0:
		return 0.0
	var karma_sign: int = 1 if karma >= 0.0 else -1
	if karma_sign == sign_needed:
		return float(choice.get("bonus", 0.0))
	return 0.0


static func absorb_grade(error_ticks: int, debuff: int, content: ContentDB) -> String:
	var perfect: int = maxi(content.trib_int("absorb_perfect_ticks", 2) - debuff, 1)
	var good: int = maxi(content.trib_int("absorb_good_ticks", 5) - debuff, perfect)
	if error_ticks <= perfect:
		return "perfect"
	if error_ticks <= good:
		return "good"
	return "miss"


static func score_of(state: TribulationState, content: ContentDB) -> float:
	if state.acts <= 1:
		var per: float = content.trib_float("rain_score_per_wave", 34.0)
		return minf(float(state.waves_guarded) * per, 100.0)
	var waves: float = float(maxi(state.waves_total, 1))
	var act1: float = (
		content.trib_float("act1_score_full", 20.0) * (float(state.waves_guarded) / waves)
	)
	var act2: float = content.trib_float("act2_score_each", 20.0) * float(state.heart_passed)
	var act3: float = 0.0
	if state.absorb_grade == "perfect":
		act3 = content.trib_float("act3_score_perfect", 20.0)
	elif state.absorb_grade == "good":
		act3 = content.trib_float("act3_score_good", 10.0)
	return clampf(act1 + act2 + act3, 0.0, 100.0)


static func outcome_for(score: float, content: ContentDB) -> String:
	if score >= content.trib_float("tribulation_ascend_score", 70.0):
		return "ascend"
	if score >= content.trib_float("tribulation_wound_score", 40.0):
		return "wounded"
	return "failed"
