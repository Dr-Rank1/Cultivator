class_name TrialInfo
extends RefCounted

## Read-only answers for the tribulation screens.


## How many of each aid the cultivator holds.
static func aids(state: GameState) -> Dictionary:
	return {
		"use_pill": TribulationPrep.pill_count(state),
		"use_talisman": state.talismans,
		"use_artifact": state.artifact_charges,
	}


## 1 when a wave is announced, 0 when it lands.
static func telegraph(state: TribulationState) -> float:
	return clampf(float(state.telegraph_left) / maxf(state.telegraph_max, 1.0), 0.0, 1.0)


## True when a guard raised now will still hold at impact.
static func in_window(state: TribulationState) -> bool:
	return state.telegraph_left > 0 and state.telegraph_left <= state.window


static func wave(state: TribulationState) -> int:
	return mini(state.wave_index + 1, state.waves_total)


static func absorb(sim: TribulationSim) -> float:
	return float(sim.state.absorb_tick) / maxf(sim.absorb_beat(), 1.0)


static func absorb_grade(sim: TribulationSim, content: ContentDB) -> String:
	return TribulationMath.absorb_grade(
		absi(sim.state.absorb_tick - sim.absorb_beat()), sim.state.act3_debuff, content
	)


static func choices(sim: TribulationSim) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for row: Dictionary in sim.current_heart().get("choices", []):
		out.append(row)
	return out


## What an aid does: {"lift": share} or {"seconds": extra guard time}.
static func aid_effect(key: String, content: ContentDB) -> Dictionary:
	if key == "use_pill":
		return {"lift": content.trib_float("resolve_pill", 0.06)}
	var ticks: float = content.trib_float("guard_window_" + key.trim_prefix("use_"), 2.0)
	return {"seconds": ticks / 10.0}


## What Tribulation Insight adds at this gate, in the same shape as aid_effect.
static func insight_effect(state: GameState, content: ContentDB) -> Dictionary:
	if int(content.tribulation_realm(state.realm_id).get("acts", 1)) > 1:
		return {"lift": TribulationOdds.insight_lift(state.tribulation_insight, content)}
	var bare: int = TribulationMath.guard_window({"dao_heart": state.dao_heart}, content)
	var prep: Dictionary = {
		"dao_heart": state.dao_heart, "tribulation_insight": state.tribulation_insight
	}
	return {"seconds": float(TribulationMath.guard_window(prep, content) - bare) / 10.0}
