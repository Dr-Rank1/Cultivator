class_name AlchemyFlow
extends RefCounted

## Furnace jobs, pill use, and toxicity.


static func start_brew(state: GameState, content: ContentDB, recipe_id: String) -> SimResult:
	if not AlchemyMath.unlocked(state, content):
		return SimResult.fail("ui.alchemy_locked")
	var recipe: Dictionary = content.recipes.get(recipe_id, {})
	if recipe.is_empty():
		return SimResult.fail("error.unknown_item")
	var slot_b: bool = state.furnace_recipe != ""
	if slot_b and (CaveFlow.furnace_slots(state, content) < 2 or state.furnace_recipe_b != ""):
		return SimResult.fail("ui.furnace_busy")
	if not _pay(state, recipe):
		return SimResult.fail("ui.need_herbs")
	var quality: String = AlchemyMath.quality_id(state, recipe)
	var seconds: float = float(recipe.get("seconds", 12.0))
	if slot_b:
		state.furnace_recipe_b = recipe_id
		state.furnace_left_b = seconds
		state.furnace_quality_b = quality
	else:
		state.furnace_recipe = recipe_id
		state.furnace_left_s = seconds
		state.furnace_quality = quality
	MetaFlow.track(state, content, "brew")
	TutorialFlow.advance(state, content, "loot_pill")
	return SimResult.success_data({"recipe": recipe_id, "seconds": seconds})


static func tick(state: GameState, content: ContentDB, seconds: float) -> void:
	Consumables.tick(state, seconds)
	if state.toxicity > 0.0:
		var extra: float = DaoTree.bonus(state, content, "tox_decay")
		state.toxicity = AlchemyMath.decay(state.toxicity, seconds, content, extra)
	if state.pill_qi_left_s > 0.0:
		state.pill_qi_left_s = maxf(state.pill_qi_left_s - seconds, 0.0)
		if state.pill_qi_left_s <= 0.0:
			state.pill_qi_mult = 1.0
	_tick_slot(state, content, seconds, false)
	_tick_slot(state, content, seconds, true)


static func preview_use(state: GameState, content: ContentDB, item_id: String) -> Dictionary:
	var item: Dictionary = content.items.get(item_id, {})
	var predicted: float = AlchemyMath.predicted_effect(state, item, content, "common")
	predicted *= Consumables.quality_mult(state, content, item)
	var next_tox: float = state.toxicity + _pill_toxicity(state, content, item)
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
	if ItemBag.count(state, item_id) <= 0.0:
		JourneyPersist.part(state, "quality").erase(item_id)
	_apply_effect(state, content, item, float(preview.get("predicted", 0.0)))
	state.toxicity = float(preview.get("next_toxicity", state.toxicity))
	var injured: bool = false
	if bool(preview.get("injury_risk", false)):
		var chance: float = content.item_float("toxicity_injury_chance", 0.25)
		if rng.randf() < chance:
			state.injured = true
			injured = true
	state.alchemy_skill = minf(state.alchemy_skill + 0.05, 3.0)
	TutorialFlow.advance(state, content, "loot_pill")
	return SimResult.success_data(
		{"predicted": preview.get("predicted", 0.0), "toxicity": state.toxicity, "injured": injured}
	)


static func preview_use_before(
	state: GameState, content: ContentDB, item: Dictionary
) -> Dictionary:
	var predicted: float = AlchemyMath.predicted_effect(state, item, content, "common")
	predicted *= Consumables.quality_mult(state, content, item)
	var next_tox: float = clampf(state.toxicity + _pill_toxicity(state, content, item), 0.0, 100.0)
	return {
		"predicted": predicted,
		"next_toxicity": next_tox,
		"injury_risk": state.toxicity > content.item_float("toxicity_injury_threshold", 70.0),
	}


static func _pill_toxicity(state: GameState, content: ContentDB, item: Dictionary) -> float:
	var shift: float = DaoTree.bonus(state, content, "pill_tox")
	return AlchemyMath.pill_toxicity(content, float(item.get("grade", 1.0)), shift)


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


static func _tick_slot(state: GameState, content: ContentDB, seconds: float, slot_b: bool) -> void:
	var recipe_id: String = state.furnace_recipe_b if slot_b else state.furnace_recipe
	if recipe_id == "":
		return
	if slot_b:
		state.furnace_left_b = maxf(state.furnace_left_b - seconds, 0.0)
		if state.furnace_left_b > 0.0:
			return
	else:
		state.furnace_left_s = maxf(state.furnace_left_s - seconds, 0.0)
		if state.furnace_left_s > 0.0:
			return
	_finish(state, content, slot_b)


static func _finish(state: GameState, content: ContentDB, slot_b: bool = false) -> void:
	var recipe_id: String = state.furnace_recipe_b if slot_b else state.furnace_recipe
	var recipe: Dictionary = content.recipes.get(recipe_id, {})
	var output: String = str(recipe.get("output", ""))
	Consumables.record_quality(
		state, content, output, state.furnace_quality_b if slot_b else state.furnace_quality
	)
	# Paid-for brews are never lost to a full bag.
	LootRoll.grant(state, output, 1.0)
	Achievements.mark(state, "brewed")
	if slot_b:
		state.furnace_recipe_b = ""
		state.furnace_left_b = 0.0
		state.furnace_quality_b = ""
	else:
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
			if state.injured:
				Achievements.mark(state, "healed")
			state.injured = false
		_:
			pass


static func can_afford(state: GameState, recipe: Dictionary) -> bool:
	var cost: Dictionary = recipe.get("cost", {})
	for item_id: String in cost.keys():
		if ItemBag.count(state, item_id) + 0.0001 < float(cost[item_id]):
			return false
	return true
