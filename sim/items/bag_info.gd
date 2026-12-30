class_name BagInfo
extends RefCounted

## Read-only queries for the bag, furnace, and forge screens.

const SLOTS: Array[String] = ["weapon", "robe", "talisman", "ring"]


static func items(state: GameState, content: ContentDB, group: String) -> Array[String]:
	var ids: Array[String] = []
	for id: String in state.inventory:
		if ItemBag.count(state, id) > 0.0 and Consumables.in_group(content, id, group):
			ids.append(id)
	return ids


static func usable(state: GameState, content: ContentDB) -> Array[String]:
	var ids: Array[String] = []
	for id: String in items(state, content, "use"):
		if Consumables.usable(content, id):
			ids.append(id)
	return ids


static func spare_gear(state: GameState, content: ContentDB) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var worn: Array = state.equipped.values()
	for inst: Dictionary in state.owned_artifacts:
		if not worn.has(str(inst.get("uid", ""))):
			out.append(inst)
	out.sort_custom(
		func(a: Dictionary, b: Dictionary) -> bool:
			return GearAdvice.score(content, a) > GearAdvice.score(content, b)
	)
	return out


static func is_full(state: GameState) -> bool:
	return ItemBag.slots_used(state) >= state.bag_capacity


static func expand_cost(content: ContentDB) -> float:
	return content.item_float("bag_upgrade_stones", 40.0)


static func better(content: ContentDB, stat: String, change: float) -> bool:
	var weights: Dictionary = content.honors.get("gear_weights", {})
	return change * float(weights.get(stat, 1.0)) > 0.0


static func totals(state: GameState, content: ContentDB) -> Dictionary:
	var stack: ModifierStack = ItemMods.from_state(state, content)
	return {
		"atk": stack.total("atk", content.combat_float("player_atk", 18.0)),
		"hp":
		(
			stack.total("hp", content.combat_float("player_hp", 120.0))
			* CombatMath.realm_stat_mult(state.realm_id, content)
		),
	}


static func brew_block(state: GameState, content: ContentDB, recipe_id: String) -> String:
	if not AlchemyMath.unlocked(state, content):
		return "ui.alchemy_locked"
	if not AlchemyFlow.can_afford(state, content.recipes.get(recipe_id, {})):
		return "ui.need_herbs"
	if state.furnace_recipe != "":
		if CaveFlow.furnace_slots(state, content) < 2 or state.furnace_recipe_b != "":
			return "ui.furnace_busy"
	return ""


## Recipes with affordable ones first.
static func recipes(state: GameState, content: ContentDB) -> Array[String]:
	var ready: Array[String] = []
	var rest: Array[String] = []
	for id: String in content.recipes:
		if AlchemyFlow.can_afford(state, content.recipes[id]):
			ready.append(id)
		else:
			rest.append(id)
	ready.append_array(rest)
	return ready


## Running brews as {id, left, ratio, quality}.
static func brews(state: GameState, content: ContentDB) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for row: Array in [
		[state.furnace_recipe, state.furnace_left_s, state.furnace_quality],
		[state.furnace_recipe_b, state.furnace_left_b, state.furnace_quality_b],
	]:
		if str(row[0]) == "":
			continue
		var total: float = float((content.recipes.get(row[0], {}) as Dictionary).get("seconds", 12))
		out.append(
			{"id": row[0], "left": row[1], "ratio": 1.0 - float(row[1]) / total, "quality": row[2]}
		)
	return out


static func recipe_for(content: ContentDB, item_id: String) -> String:
	for id: String in content.recipes:
		if str(content.recipes[id].get("output", "")) == item_id:
			return id
	return ""


static func missing(state: GameState, content: ContentDB, recipe_id: String) -> String:
	var cost: Dictionary = (content.recipes.get(recipe_id, {}) as Dictionary).get("cost", {})
	for id: String in cost:
		if ItemBag.count(state, id) + 0.0001 < float(cost[id]):
			return id
	return ""


static func upgrade_cost(content: ContentDB) -> float:
	return content.item_float("upgrade_stones", 25.0)


static func upgrade_block(state: GameState, content: ContentDB, inst: Dictionary) -> String:
	if ArtifactFlow._next_rarity(str(inst.get("rarity", "mortal"))) == "":
		return "ui.artifact_max"
	if state.stones < upgrade_cost(content) or ItemBag.count(state, "spirit_ore") < 1.0:
		return "ui.need_upgrade"
	return ""


static func refine_block(state: GameState, inst: Dictionary, element: String) -> String:
	if ArtifactFlow.free_inlay(inst, element) < 0:
		return "error.refine_slot"
	if ItemBag.count(state, "refine_stone") < CaveFlow.refine_cost(state):
		return "ui.need_refine_stone"
	return ""
