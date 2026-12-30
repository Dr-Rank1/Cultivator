class_name CultivationCmds
extends RefCounted

## Breath, breakthrough, and seclusion commands.


static func breath_tap(state: GameState, content: ContentDB, events: EventLog) -> SimResult:
	if not state.life_started or state.dead:
		return SimResult.fail("ui.break_no_life")
	var extra: float = DaoTree.bonus(state, content, "breath_good")
	var grade: String = CultivationMath.breath_grade(state.breath_phase, content, extra)
	var bonus: float = CultivationMath.breath_bonus(grade, state.breath_combo, content)
	if grade == "miss":
		state.breath_combo = 0
	else:
		var cap: int = int(content.tuning_float("breath_combo_cap", 10.0))
		state.breath_combo = mini(state.breath_combo + 1, cap)
	state.qi += bonus
	state.breath_count += 1
	MetaFlow.track(state, content, "breath")
	MetaFlow.track(state, content, "qi", bonus)
	if state.breath_count == 1:
		TutorialFlow.advance(state, content, "meditate")
	events.push(SimEvent.new("breath_tap", {"grade": grade, "qi": bonus}))
	return SimResult.success_data({"grade": grade, "qi": bonus, "combo": state.breath_combo})


static func breakthrough(state: GameState, content: ContentDB, events: EventLog) -> SimResult:
	var block: String = CultivationMath.breakthrough_block_key(state, content)
	if block != "":
		return SimResult.fail(block)
	if CultivationMath.at_major_gate(state, content):
		return SimResult.fail("ui.tribulation_prep")
	var cost: float = CultivationMath.stage_cost(state, content)
	state.qi -= cost
	state.stage_index += 1
	state.break_count += 1
	MetaFlow.track(state, content, "breakthrough")
	events.push(SimEvent.new("breakthrough", {"stage": state.stage_index}))
	return SimResult.success_data({"stage": state.stage_index})


static func start_seclusion(
	state: GameState, content: ContentDB, events: EventLog, seconds: float
) -> SimResult:
	var block: String = CultivationMath.seclusion_block_key(state, content)
	if block != "":
		return SimResult.fail(block)
	if seconds <= 0.0:
		return SimResult.fail("error.seclusion_duration")
	var cap: float = CultivationMath.seclusion_cap_seconds(state, content)
	state.seclusion_remaining = minf(seconds, cap)
	events.push(SimEvent.new("seclusion_started", {"seconds": state.seclusion_remaining}))
	return SimResult.success_data({"seconds": state.seclusion_remaining})
