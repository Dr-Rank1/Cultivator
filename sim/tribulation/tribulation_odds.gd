class_name TribulationOdds
extends RefCounted

## What preparation and past failures add to a tribulation, and the odds that follow.

const CHECKS: int = 3
const SEARCH_STEPS: int = 24


## Absolute gain in the chance to ascend from the pill and Tribulation Insight.
static func lift(prep: Dictionary, content: ContentDB) -> float:
	var gain: float = insight_lift(int(prep.get("tribulation_insight", 0)), content)
	if bool(prep.get("use_pill", false)):
		gain += content.trib_float("resolve_pill", 0.06)
	return gain


static func insight_lift(insight: int, content: ContentDB) -> float:
	return float(insight) * content.trib_float("resolve_per_insight", 0.01)


## Chance of each Heart Demon check when the best answer is chosen.
static func heart_chances(dao_heart: float, karma: float, content: ContentDB) -> Array[float]:
	var out: Array[float] = []
	var nodes: Array = content.heart_nodes()
	for i: int in mini(CHECKS, nodes.size()):
		var best: float = 0.0
		for choice: Dictionary in (nodes[i] as Dictionary).get("choices", []):
			best = maxf(best, TribulationMath.choice_bonus(choice, karma))
		out.append(TribulationMath.heart_chance(dao_heart, karma, best, content))
	return out


## Chance to ascend with every wave guarded and a perfect absorption.
static func ascend_chance(chances: Array[float], rescue: float, content: ContentDB) -> float:
	var spread: Array[float] = [1.0]
	for chance: float in chances:
		var held: float = chance + (1.0 - chance) * rescue
		var next: Array[float] = []
		next.resize(spread.size() + 1)
		next.fill(0.0)
		for k: int in spread.size():
			next[k] += spread[k] * (1.0 - held)
			next[k + 1] += spread[k] * held
		spread = next
	var probe: TribulationState = TribulationState.new()
	probe.acts = 3
	probe.waves_guarded = probe.waves_total
	probe.absorb_grade = "perfect"
	var total: float = 0.0
	for k: int in spread.size():
		probe.heart_passed = k
		var score: float = TribulationMath.score_of(probe, content)
		if TribulationMath.outcome_for(score, content) == "ascend":
			total += spread[k]
	return total


## Chance that a faltering heart holds after all. Sized so the odds rise by lift().
static func rescue(prep: Dictionary, content: ContentDB) -> float:
	var gain: float = lift(prep, content)
	if gain <= 0.0:
		return 0.0
	var chances: Array[float] = heart_chances(
		float(prep.get("dao_heart", 50.0)), float(prep.get("karma", 0.0)), content
	)
	var base: float = ascend_chance(chances, 0.0, content)
	var want: float = minf(base + gain, maxf(base, content.trib_float("resolve_cap", 0.95)))
	var low: float = 0.0
	var high: float = 1.0
	for _i: int in SEARCH_STEPS:
		var mid: float = (low + high) * 0.5
		if ascend_chance(chances, mid, content) < want:
			low = mid
		else:
			high = mid
	return (low + high) * 0.5


## Odds for the preparation screen. The top of the band assumes clean play.
static func band(realm_id: String, prep: Dictionary, content: ContentDB) -> Dictionary:
	var record: Dictionary = content.tribulation_realm(realm_id)
	var extra: float = float(
		(
			TribulationMath.guard_window(prep, content)
			- TribulationMath.guard_window({"dao_heart": prep.get("dao_heart", 50.0)}, content)
		)
	)
	var high: float = 0.0
	var low: float = 0.0
	if int(record.get("acts", 1)) <= 1:
		var wave: float = (
			content.trib_float("preview_rain_wave", 0.9)
			+ extra * content.trib_float("preview_rain_per_tick", 0.01)
		)
		high = pow(minf(wave, 0.99), float(record.get("waves", 3)))
		low = high - content.trib_float("preview_band", 0.1)
	else:
		var chances: Array[float] = heart_chances(
			float(prep.get("dao_heart", 50.0)), float(prep.get("karma", 0.0)), content
		)
		high = ascend_chance(chances, rescue(prep, content), content)
		var slack: float = (
			content.trib_float("preview_band", 0.1)
			- extra * content.trib_float("preview_band_per_tick", 0.01)
		)
		low = high - maxf(slack, content.trib_float("preview_band_min", 0.04))
	return {"estimate": high, "low": maxf(low, 0.0), "high": high}
