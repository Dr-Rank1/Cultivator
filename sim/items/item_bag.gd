class_name ItemBag
extends RefCounted

## Inventory stacks, capacity, and legacy currency mirrors.


static func count(state: GameState, item_id: String) -> float:
	return float(state.inventory.get(item_id, 0.0))


static func slots_used(state: GameState) -> int:
	var used: int = 0
	for item_id: String in state.inventory.keys():
		if float(state.inventory[item_id]) > 0.0:
			used += 1
	used += state.owned_artifacts.size()
	return used


static func can_add(state: GameState, content: ContentDB, item_id: String, amount: float) -> bool:
	if amount <= 0.0:
		return true
	if item_id == "stones" or item_id == "insight":
		return true
	var have: float = count(state, item_id)
	if have <= 0.0 and slots_used(state) >= state.bag_capacity:
		return false
	var cap: float = stack_cap(content, item_id)
	return have + amount <= cap + 0.0001


static func add(state: GameState, content: ContentDB, item_id: String, amount: float) -> bool:
	if amount == 0.0:
		return true
	if item_id == "stones":
		state.stones = maxf(state.stones + amount, 0.0)
		return true
	if item_id == "insight":
		state.insight = maxf(state.insight + amount, 0.0)
		return true
	if amount < 0.0:
		return remove(state, item_id, -amount)
	if not can_add(state, content, item_id, amount):
		return false
	state.inventory[item_id] = count(state, item_id) + amount
	sync_legacy(state)
	return true


static func remove(state: GameState, item_id: String, amount: float) -> bool:
	if amount <= 0.0:
		return true
	if count(state, item_id) + 0.0001 < amount:
		return false
	var left: float = count(state, item_id) - amount
	if left <= 0.0001:
		state.inventory.erase(item_id)
	else:
		state.inventory[item_id] = left
	sync_legacy(state)
	return true


static func stack_cap(content: ContentDB, item_id: String) -> float:
	var item: Dictionary = content.items.get(item_id, {})
	if item.is_empty():
		return content.item_float("stack_default", 99.0)
	return float(item.get("stack", content.item_float("stack_default", 99.0)))


static func sync_legacy(state: GameState) -> void:
	state.herbs = count(state, "herbs")
	state.foundation_pills = int(count(state, "foundation_pill"))
	state.core_pills = int(count(state, "core_pill"))
	state.nascent_pills = int(count(state, "nascent_pill"))
	state.talismans = int(count(state, "talisman") + count(state, "ward_talisman"))
	state.artifact_charges = state.owned_artifacts.size()


static func migrate_legacy(state: GameState) -> void:
	if state.inventory.is_empty():
		if state.herbs > 0.0:
			state.inventory["herbs"] = state.herbs
		if state.foundation_pills > 0:
			state.inventory["foundation_pill"] = float(state.foundation_pills)
		if state.core_pills > 0:
			state.inventory["core_pill"] = float(state.core_pills)
		if state.nascent_pills > 0:
			state.inventory["nascent_pill"] = float(state.nascent_pills)
		if state.talismans > 0:
			state.inventory["talisman"] = float(state.talismans)
	sync_legacy(state)
