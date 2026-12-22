class_name AlchemyFlow
extends RefCounted

## Furnace jobs, pill use, and toxicity.


static func start_brew(state: GameState, content: ContentDB, recipe_id: String) -> SimResult:
	if not AlchemyMath.unlocked(state, content):
		return SimResult.fail("ui.alchemy_locked")
	if state.furnace_recipe != "":
		return SimResult.fail("ui.furnace_busy")
	var recipe: Dictionary = content.recipes.get(recipe_id, {})
	if recipe.is_empty():
		return SimResult.fail("error.unknown_item")
	if not _pay(state, recipe):
		return SimResult.fail("ui.need_herbs")
	state.furnace_recipe = recipe_id
	state.furnace_left_s = float(recipe.get("seconds", 12.0))
	state.furnace_quality = AlchemyMath.quality_id(state, recipe)
	return SimResult.success_data({"recipe": recipe_id, "seconds": state.furnace_left_s})


static func tick(state: GameState, content: ContentDB, seconds: float) -> void:
	state.toxicity = AlchemyMath.decay(state.toxicity, seconds, content)
	if state.pill_qi_left_s > 0.0:
		state.pill_qi_left_s = maxf(state.pill_qi_left_s - seconds, 0.0)
		if state.pill_qi_left_s <= 0.0:
			state.pill_qi_mult = 1.0
	if state.furnace_recipe == "":
		return
	state.furnace_left_s = maxf(state.furnace_left_s - seconds, 0.0)
	if state.furnace_left_s > 0.0:
		return
	_finish(state, content)


static func preview_use(state: GameState, content: ContentDB, item_id: String) -> Dictionary:
	var item: Dictionary = content.items.get(item_id, {})
	var quality: String = str(item.get("quality", "common"))
	var predicted: float = AlchemyMath.predicted_effect(state, item, content, quality)
	var next_tox: float = (
		state.toxicity + AlchemyMath.pill_toxicity(content, float(item.get("grade", 1.0)))
	)
	return {
		"toxicity": state.toxicity,
		"predicted": predicted,
		"next_toxicity": clampf(next_tox, 0.0, 100.0),
		"warn": next_tox > content.item_float("toxicity_warn", 50.0),
		"injury_risk": state.toxicity > content.item_float("toxicity_injury_threshold", 70.0),
		"use": str(item.get("use", "")),
	}


static func use_pill(
	state: GameState, content: ContentDB, rng: SimRng, item_id: String
) -> SimResult:
	var item: Dictionary = content.items.get(item_id, {})
	if item.is_empty() or str(item.get("kind", "")) != "pill":
		return SimResult.fail("error.unknown_item")
	if not ItemBag.remove(state, item_id, 1.0):
		return SimResult.fail("ui.need_pill")
	var preview: Dictionary = preview_use_before(state, content, item)
	_apply_effect(state, content, item, float(preview.get("predicted", 0.0)))
	state.toxicity = float(preview.get("next_toxicity", state.toxicity))
	var injured: bool = false
	if bool(preview.get("injury_risk", false)):
		var chance: float = content.item_float("toxicity_injury_chance", 0.25)
		if rng.randf() < chance:
			state.injured = true
			injured = true
	state.alchemy_skill = minf(state.alchemy_skill + 0.05, 3.0)
	return SimResult.success_data(
		{"predicted": preview.get("predicted", 0.0), "toxicity": state.toxicity, "injured": injured}
	)


static func preview_use_before(
	state: GameState, content: ContentDB, item: Dictionary
) -> Dictionary:
	var quality: String = str(item.get("quality", "common"))
	var predicted: float = AlchemyMath.predicted_effect(state, item, content, quality)
	var next_tox: float = clampf(
		state.toxicity + AlchemyMath.pill_toxicity(content, float(item.get("grade", 1.0))),
		0.0,
		100.0
	)
	return {
		"predicted": predicted,
		"next_toxicity": next_tox,
		"injury_risk": state.toxicity > content.item_float("toxicity_injury_threshold", 70.0),
	}


static func _pay(state: GameState, recipe: Dictionary) -> bool:
	var cost_raw: Variant = recipe.get("cost", {})
	if typeof(cost_raw) != TYPE_DICTIONARY:
		return false
	var cost: Dictionary = cost_raw
	for item_id: String in cost.keys():
		if ItemBag.count(state, item_id) + 0.0001 < float(cost[item_id]):
			return false
	for item_id: String in cost.keys():
		ItemBag.remove(state, item_id, float(cost[item_id]))
	return true


static func _finish(state: GameState, content: ContentDB) -> void:
	var recipe: Dictionary = content.recipes.get(state.furnace_recipe, {})
	var output: String = str(recipe.get("output", ""))
	ItemBag.add(state, content, output, 1.0)
	state.furnace_recipe = ""
	state.furnace_left_s = 0.0
	state.furnace_quality = ""
	state.alchemy_skill = minf(state.alchemy_skill + 0.1, 3.0)


static func _apply_effect(
	state: GameState, content: ContentDB, item: Dictionary, predicted: float
) -> void:
	match str(item.get("use", "")):
		"qi":
			state.pill_qi_mult = 1.0 + predicted
			state.pill_qi_left_s = content.item_float("pill_qi_seconds", 180.0)
		"years":
			state.lifespan_years += predicted
		"atk":
			state.atk_bonus += predicted
		"heart":
			state.dao_heart = clampf(state.dao_heart + predicted, 0.0, 100.0)
		"heal":
			state.injured = false
		_:
			pass
