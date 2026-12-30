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
