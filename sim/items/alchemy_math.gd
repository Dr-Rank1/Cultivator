class_name AlchemyMath
extends RefCounted

## Toxicity curve, pill effect, and brew quality.


static func effect_mult(toxicity: float, content: ContentDB) -> float:
	var floor_v: float = content.item_float("toxicity_effect_floor", 0.25)
	var scale: float = content.item_float("toxicity_effect_scale", 0.75)
	return maxf(floor_v, 1.0 - toxicity / 100.0 * scale)


static func pill_toxicity(content: ContentDB, grade: float, shift: float = 0.0) -> float:
	return maxf(content.item_float("toxicity_per_pill", 12.0) * grade + shift, 0.0)


static func decay(toxicity: float, seconds: float, content: ContentDB, extra: float = 0.0) -> float:
	var per_hour: float = content.item_float("toxicity_decay_per_hour", 8.0) + extra
	return clampf(toxicity - per_hour * seconds / 3600.0, 0.0, 100.0)


static func quality_id(state: GameState, recipe: Dictionary) -> String:
	var score: float = state.alchemy_skill
	var element: String = str(recipe.get("element", ""))
	if element != "" and element == state.root_primary:
		score += 1.0
	if score >= 2.0:
		return "perfect"
	if score >= 1.0:
		return "fine"
	if score >= 0.4:
		return "common"
	return "crude"


static func quality_mult(quality: String, content: ContentDB) -> float:
	return content.item_float("quality_%s" % quality, 1.0)


static func predicted_effect(
	state: GameState, item: Dictionary, content: ContentDB, quality: String
) -> float:
	var base: float = float(item.get("power", 0.0))
	return base * quality_mult(quality, content) * effect_mult(state.toxicity, content)


static func unlocked(state: GameState, content: ContentDB) -> bool:
	if state.alchemy_unlocked:
		return true
	var need: int = int(content.item_float("alchemy_unlock_realm", 1.0))
	return content.realm_order(state.realm_id) >= need
