class_name ArtifactFlow
extends RefCounted

## Equip, refine, dismantle, and upgrade for owned artifacts.


static func find(state: GameState, uid: String) -> Dictionary:
	for row_raw: Variant in state.owned_artifacts:
		if typeof(row_raw) != TYPE_DICTIONARY:
			continue
		var row: Dictionary = row_raw
		if str(row.get("uid", "")) == uid:
			return row
	return {}


static func grant(state: GameState, content: ContentDB, def_id: String, rng: SimRng) -> String:
	var def: Dictionary = content.artifacts.get(def_id, {})
	if def.is_empty():
		return ""
	if ItemBag.slots_used(state) >= state.bag_capacity:
		return ""
	state.artifact_seq += 1
	var uid: String = "a%d" % state.artifact_seq
	var rarity: String = str(def.get("rarity", "mortal"))
	var slots: int = int(content.item_float("refine_%s" % rarity, 0.0))
	var inlays: Array[String] = []
	for _i: int in slots:
		inlays.append("")
	(
		state
		. owned_artifacts
		. append(
			{
				"uid": uid,
				"def_id": def_id,
				"rarity": rarity,
				"inlays": inlays,
				"seed": rng.randi_range(1, 99999) if rng != null else 1,
			}
		)
	)
	ItemBag.sync_legacy(state)
	return uid


static func equip(state: GameState, content: ContentDB, uid: String) -> SimResult:
	var inst: Dictionary = find(state, uid)
	if inst.is_empty():
		return SimResult.fail("error.unknown_item")
	var def: Dictionary = content.artifacts.get(str(inst.get("def_id", "")), {})
	var slot: String = str(def.get("slot", ""))
	if slot.is_empty():
		return SimResult.fail("error.unknown_item")
	state.equipped[slot] = uid
	return SimResult.success_data({"slot": slot, "uid": uid})


static func unequip(state: GameState, slot: String) -> SimResult:
	state.equipped.erase(slot)
	return SimResult.success()


static func refine(
	state: GameState, _content: ContentDB, uid: String, index: int, element: String
) -> SimResult:
	var inst: Dictionary = find(state, uid)
	if inst.is_empty():
		return SimResult.fail("error.unknown_item")
	var inlays: Array = inst.get("inlays", [])
	if index < 0 or index >= inlays.size():
		return SimResult.fail("error.refine_slot")
	var cost: float = CaveFlow.refine_cost(state)
	if cost > 0.0 and not ItemBag.remove(state, "refine_stone", cost):
		return SimResult.fail("ui.need_refine_stone")
	inlays[index] = element
	inst["inlays"] = inlays
	_store(state, inst)
	return SimResult.success()


static func dismantle(state: GameState, content: ContentDB, uid: String) -> SimResult:
	var inst: Dictionary = find(state, uid)
	if inst.is_empty():
		return SimResult.fail("error.unknown_item")
	_unequip_uid(state, uid)
	_erase(state, uid)
	var refund: float = content.item_float("dismantle_refund", 0.5)
	ItemBag.add(state, content, "spirit_dust", maxf(1.0, refund * 2.0))
	ItemBag.add(state, content, "iron_ore", 1.0)
	return SimResult.success()


static func upgrade(state: GameState, content: ContentDB, uid: String) -> SimResult:
	var inst: Dictionary = find(state, uid)
	if inst.is_empty():
		return SimResult.fail("error.unknown_item")
	var next: String = _next_rarity(str(inst.get("rarity", "mortal")))
	if next == "":
		return SimResult.fail("ui.artifact_max")
	var cost: float = content.item_float("upgrade_stones", 25.0)
	if state.stones < cost or not ItemBag.remove(state, "spirit_ore", 1.0):
		return SimResult.fail("ui.need_upgrade")
	state.stones -= cost
	inst["rarity"] = next
	var slots: int = int(content.item_float("refine_%s" % next, 0.0))
	var inlays: Array = inst.get("inlays", [])
	while inlays.size() < slots:
		inlays.append("")
	inst["inlays"] = inlays
	_store(state, inst)
	return SimResult.success_data({"rarity": next})


## Each rarity gained through upgrades strengthens the affixes.
static func upgrade_lift(inst: Dictionary, def: Dictionary, content: ContentDB) -> float:
	var ladder: Array[String] = ["mortal", "spirit", "earth", "heaven"]
	var steps: int = (
		ladder.find(str(inst.get("rarity", "mortal")))
		- ladder.find(str(def.get("rarity", "mortal")))
	)
	return 1.0 + float(maxi(steps, 0)) * content.item_float("upgrade_affix_bonus", 0.2)


static func _next_rarity(rarity: String) -> String:
	match rarity:
		"mortal":
			return "spirit"
		"spirit":
			return "earth"
		"earth":
			return "heaven"
		_:
			return ""


static func _store(state: GameState, inst: Dictionary) -> void:
	for i: int in state.owned_artifacts.size():
		var row: Dictionary = state.owned_artifacts[i]
		if str(row.get("uid", "")) == str(inst.get("uid", "")):
			state.owned_artifacts[i] = inst
			return


static func _erase(state: GameState, uid: String) -> void:
	var kept: Array[Dictionary] = []
	for row_raw: Variant in state.owned_artifacts:
		if typeof(row_raw) != TYPE_DICTIONARY:
			continue
		var row: Dictionary = row_raw
		if str(row.get("uid", "")) != uid:
			kept.append(row)
	state.owned_artifacts = kept
	ItemBag.sync_legacy(state)


static func _unequip_uid(state: GameState, uid: String) -> void:
	var drop: Array[String] = []
	for slot: String in state.equipped.keys():
		if str(state.equipped[slot]) == uid:
			drop.append(slot)
	for slot: String in drop:
		state.equipped.erase(slot)


## First inlay slot that does not already hold this element, or -1.
static func free_inlay(inst: Dictionary, element: String) -> int:
	var inlays: Array = inst.get("inlays", [])
	for i: int in inlays.size():
		if str(inlays[i]) != element:
			return i
	return -1
