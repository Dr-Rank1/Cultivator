class_name CombatMath
extends RefCounted

## Element, resonance, and damage formulas. No nodes.

const ELEMENTS: Array[String] = ["wood", "fire", "earth", "metal", "water"]
const OVERCOMES: Dictionary = {
	"wood": "earth",
	"earth": "water",
	"water": "fire",
	"fire": "metal",
	"metal": "wood",
}
const GENERATES: Dictionary = {
	"wood": "fire",
	"fire": "earth",
	"earth": "metal",
	"metal": "water",
	"water": "wood",
}


static func element_mult(attacker: String, defender: String, content: ContentDB) -> float:
	if str(OVERCOMES.get(attacker, "")) == defender:
		return content.combat_float("elem_overcome", 1.5)
	if str(OVERCOMES.get(defender, "")) == attacker:
		return content.combat_float("elem_overcome_by", 0.75)
	return content.combat_float("elem_neutral", 1.0)


static func next_resonance(
	last_element: String, stacks: int, cast_element: String, content: ContentDB
) -> int:
	if last_element.is_empty() or last_element == cast_element:
		return stacks
	if str(GENERATES.get(last_element, "")) == cast_element:
		return mini(stacks + 1, content.combat_int("resonance_max_stacks", 4))
	return 0


static func resonance_mult(stacks: int, content: ContentDB) -> float:
	return 1.0 + float(stacks) * content.combat_float("resonance_per_stack", 0.1)


static func raw_damage(
	power: float, atk: float, defense: float, elem_mult: float, res_mult: float, realm_mult: float
) -> float:
	var denom: float = atk + defense
	var ratio: float = 0.0 if denom <= 0.0 else atk / denom
	return power * ratio * elem_mult * res_mult * realm_mult


static func realm_stat_mult(realm_id: String, content: ContentDB) -> float:
	match realm_id:
		"qi_condensation":
			return content.combat_float("realm_stat_qi", 1.6)
		"foundation":
			return content.combat_float("realm_stat_foundation", 2.6)
		"core_formation":
			return content.combat_float("realm_stat_core", 4.2)
		"nascent_soul":
			return content.combat_float("realm_stat_nascent", 6.8)
		_:
			return content.combat_float("realm_stat_body", 1.0)
