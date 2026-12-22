class_name ItemMods
extends RefCounted

## Builds the ModifierStack from origin, pills, injury, and artifacts.


static func from_state(state: GameState, content: ContentDB) -> ModifierStack:
	var stack: ModifierStack = ModifierStack.new()
	stack.add_mod("spirit_array", "qi_gain", "mult", 1.0 + state.spirit_array_bonus)
	stack.add_mod("dao_tree", "qi_gain", "mult", 1.0 + state.dao_qi_bonus)
	stack.add_mod("pill", "qi_gain", "mult", state.pill_qi_mult)
	stack.add_mod("harmony", "qi_gain", "mult", state.harmony_mult)
	stack.add_mod("injury", "qi_gain", "mult", CultivationMath.injury_mult(state, content))
	stack.add_mod("origin", "hp", "mult", 1.0 + state.hp_bonus)
	stack.add_mod("origin", "atk", "mult", 1.0 + state.atk_bonus)
	stack.add_mod("injury", "hp", "mult", CultivationMath.injury_mult(state, content))
	stack.add_mod("injury", "atk", "mult", CultivationMath.injury_mult(state, content))
	_add_artifacts(stack, state, content)
	return stack


static func apply_combat(combat: CombatSim, state: GameState, content: ContentDB) -> void:
	if combat == null:
		return
	var stack: ModifierStack = from_state(state, content)
	var hp: float = stack.total("hp", content.combat_float("player_hp", 120.0))
	var atk: float = stack.total("atk", content.combat_float("player_atk", 18.0))
	combat.state.player.max_hp = hp
	combat.state.player.hp = hp
	combat.state.player.atk = atk
	combat.state.player.cooldown_mult = stack.total("cooldown", 1.0)


static func _add_artifacts(stack: ModifierStack, state: GameState, content: ContentDB) -> void:
	for slot: String in state.equipped.keys():
		var uid: String = str(state.equipped[slot])
		var inst: Dictionary = ArtifactFlow.find(state, uid)
		if inst.is_empty():
			continue
		var def: Dictionary = content.artifacts.get(str(inst.get("def_id", "")), {})
		var source: String = "artifact.%s" % str(inst.get("def_id", uid))
		var affixes: Variant = def.get("affixes", [])
		if typeof(affixes) == TYPE_ARRAY:
			for affix_raw: Variant in affixes:
				if typeof(affix_raw) != TYPE_DICTIONARY:
					continue
				var affix: Dictionary = affix_raw
				stack.add_mod(
					source,
					str(affix.get("stat", "")),
					str(affix.get("kind", "add")),
					float(affix.get("amount", 0.0))
				)
		_add_inlays(stack, inst, def, content, source)


static func _add_inlays(
	stack: ModifierStack, inst: Dictionary, def: Dictionary, content: ContentDB, source: String
) -> void:
	var inlays: Variant = inst.get("inlays", [])
	if typeof(inlays) != TYPE_ARRAY:
		return
	var element: String = str(def.get("element", ""))
	var bonus: float = content.item_float("inlay_elem_bonus", 0.08)
	for inlay_raw: Variant in inlays:
		if str(inlay_raw) == element and element != "":
			stack.add_mod(source + ".inlay", "atk", "mult", 1.0 + bonus)
