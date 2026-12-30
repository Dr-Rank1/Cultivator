class_name GearAdvice
extends RefCounted

## Compares artifacts and suggests the best one per slot.


## Stat totals of one owned artifact, with upgrades applied.
static func stats(content: ContentDB, inst: Dictionary) -> Dictionary:
	var out: Dictionary = {}
	var def: Dictionary = content.artifacts.get(str(inst.get("def_id", "")), {})
	var lift: float = ArtifactFlow.upgrade_lift(inst, def, content)
	for affix: Dictionary in def.get("affixes", []):
		var amount: float = float(affix.get("amount", 0.0))
		var stat: String = str(affix.get("stat", ""))
		var gain: float = (
			(amount - 1.0) * lift if str(affix.get("kind", "")) == "mult" else amount * lift
		)
		out[stat] = float(out.get(stat, 0.0)) + gain
	return out


static func score(content: ContentDB, inst: Dictionary) -> float:
	if inst.is_empty():
		return -1.0
	var weights: Dictionary = content.honors.get("gear_weights", {})
	var total: float = 0.0
	var have: Dictionary = stats(content, inst)
	for stat: String in have:
		total += float(have[stat]) * float(weights.get(stat, 0.0))
	return total


static func slot_of(content: ContentDB, inst: Dictionary) -> String:
	return str(
		(content.artifacts.get(str(inst.get("def_id", "")), {}) as Dictionary).get("slot", "")
	)


static func worn(state: GameState, content: ContentDB, inst: Dictionary) -> Dictionary:
	return ArtifactFlow.find(state, str(state.equipped.get(slot_of(content, inst), "")))


## Change per stat if this artifact replaced the worn one.
static func delta(state: GameState, content: ContentDB, inst: Dictionary) -> Dictionary:
	var mine: Dictionary = stats(content, inst)
	var other: Dictionary = stats(content, worn(state, content, inst))
	var out: Dictionary = {}
	for stat: String in mine.keys() + other.keys():
		var change: float = float(mine.get(stat, 0.0)) - float(other.get(stat, 0.0))
		if not is_zero_approx(change):
			out[stat] = change
	return out


## Uids worth equipping: the best upgrade in each slot.
static func suggestions(state: GameState, content: ContentDB) -> Array[String]:
	var best: Dictionary = {}
	for inst: Dictionary in state.owned_artifacts:
		var slot: String = slot_of(content, inst)
		var rival: Dictionary = best.get(slot, worn(state, content, inst))
		if score(content, inst) > score(content, rival) + 0.001:
			best[slot] = inst
	var uids: Array[String] = []
	for slot: String in best:
		uids.append(str(best[slot]["uid"]))
	return uids


static func equip_best(state: GameState, content: ContentDB) -> SimResult:
	var uids: Array[String] = suggestions(state, content)
	if uids.is_empty():
		return SimResult.fail("error.not_ready")
	for uid: String in uids:
		ArtifactFlow.equip(state, content, uid)
	return SimResult.success_data({"count": uids.size()})
