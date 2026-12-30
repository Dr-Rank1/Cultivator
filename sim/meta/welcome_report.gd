class_name WelcomeReport
extends RefCounted

## What changed while the player was away.


static func before(state: GameState) -> Dictionary:
	return {
		"qi": state.qi,
		"age": state.age_years,
		"stones": state.stones,
		"insight": state.insight,
		"inventory": state.inventory.duplicate(),
		"cave": state.cave_ranks.duplicate(),
		"gear": state.owned_artifacts.size(),
	}


static func after(
	state: GameState, content: ContentDB, was: Dictionary, seconds: float
) -> Dictionary:
	var items: Dictionary = {}
	var old: Dictionary = was["inventory"]
	for item_id: String in state.inventory:
		var gain: float = ItemBag.count(state, item_id) - float(old.get(item_id, 0.0))
		if gain >= 0.01:
			items[item_id] = gain
	var built: Array[String] = []
	var cave: Dictionary = was["cave"]
	for building_id: String in state.cave_ranks:
		if int(state.cave_ranks[building_id]) > int(cave.get(building_id, 0)):
			built.append(building_id)
	var qi: float = state.qi - float(was["qi"])
	return {
		"seconds": seconds,
		"qi": qi,
		"years": state.age_years - float(was["age"]),
		"stones": state.stones - float(was["stones"]),
		"insight": state.insight - float(was["insight"]),
		"items": items,
		"built": built,
		"gear": maxi(state.owned_artifacts.size() - int(was["gear"]), 0),
		"show": qi > 0.0 and seconds >= float(content.honors.get("welcome_min_s", 60.0)),
	}
