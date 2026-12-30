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
	stack.add_mod("dao_tree", "hp", "mult", 1.0 + state.dao_hp_bonus)
	stack.add_mod("dao_tree", "atk", "mult", 1.0 + state.dao_atk_bonus)
	stack.add_mod("injury", "hp", "mult", CultivationMath.injury_mult(state, content))
	stack.add_mod("injury", "atk", "mult", CultivationMath.injury_mult(state, content))
	_add_artifacts(stack, state, content)
	_add_sect(stack, state, content)
	_add_mastery(stack, state, content)
	Consumables.add_mods(stack, state)
	return stack


static func apply_combat(combat: CombatSim, state: GameState, content: ContentDB) -> void:
	if combat == null:
		return
	var stack: ModifierStack = from_state(state, content)
	var hp: float = stack.total("hp", content.combat_float("player_hp", 120.0))
	hp *= combat.state.player.realm_stat
	var atk: float = stack.total("atk", content.combat_float("player_atk", 18.0))
	combat.state.player.max_hp = hp
	combat.state.player.hp = hp
	combat.state.player.atk = atk
	combat.state.player.cooldown_mult = stack.total("cooldown", 1.0)
	combat.tune().apply_dao(state, content)


static func _add_sect(stack: ModifierStack, state: GameState, content: ContentDB) -> void:
	if state.sect_id == "":
		return
	var sect: Dictionary = content.sects.get(state.sect_id, {})
	if sect.is_empty():
		return
	stack.add_mod(
		"sect.%s" % state.sect_id,
		str(sect.get("perk_stat", "atk")),
		"mult",
		float(sect.get("perk_mult", 1.0))
	)


static func _add_mastery(stack: ModifierStack, state: GameState, content: ContentDB) -> void:
	var total: float = 0.0
	for technique_id: String in state.technique_mastery.keys():
		total += float(state.technique_mastery[technique_id])
	if total <= 0.0:
		return
	var per: float = float(content.cave_tuning.get("mastery_atk_per_point", 0.01))
	var cap: float = float(content.cave_tuning.get("mastery_atk_cap", 0.2))
	stack.add_mod("library", "atk", "mult", 1.0 + minf(total * per, cap))


static func _add_artifacts(stack: ModifierStack, state: GameState, content: ContentDB) -> void:
	for slot: String in state.equipped.keys():
		var uid: String = str(state.equipped[slot])
		var inst: Dictionary = ArtifactFlow.find(state, uid)
		if inst.is_empty():
			continue
		var def: Dictionary = content.artifacts.get(str(inst.get("def_id", "")), {})
		var source: String = "artifact.%s" % str(inst.get("def_id", uid))
		var affixes: Variant = def.get("affixes", [])
		var lift: float = ArtifactFlow.upgrade_lift(inst, def, content)
		if typeof(affixes) == TYPE_ARRAY:
			for affix_raw: Variant in affixes:
				if typeof(affix_raw) != TYPE_DICTIONARY:
					continue
				var affix: Dictionary = affix_raw
				var kind: String = str(affix.get("kind", "add"))
				var amount: float = float(affix.get("amount", 0.0))
				amount = 1.0 + (amount - 1.0) * lift if kind == "mult" else amount * lift
				stack.add_mod(source, str(affix.get("stat", "")), kind, amount)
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
