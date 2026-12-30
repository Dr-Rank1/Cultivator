class_name CombatHit
extends RefCounted

## Damage, effects, intents, and loot for one duel.


static func deal(
	sim_state: CombatState,
	content: ContentDB,
	attacker: CombatActor,
	defender: CombatActor,
	power: float,
	element: String,
	targeting: String,
	against_player: bool,
	use_resonance: bool
) -> void:
	var tune: CombatTune = CombatTune.new()
	tune.load_from(content)
	deal_fast(
		sim_state,
		attacker,
		defender,
		power,
		element,
		targeting,
		against_player,
		use_resonance,
		tune,
		against_player
	)


static func deal_fast(
	sim_state: CombatState,
	attacker: CombatActor,
	defender: CombatActor,
	power: float,
	element: String,
	targeting: String,
	against_player: bool,
	use_resonance: bool,
	tune: CombatTune,
	can_parry: bool
) -> void:
	var stacks: int = attacker.resonance if use_resonance else 0
	var elem_mult: float = tune.elem_neutral
	if CombatMath.OVERCOMES.get(element, "") == defender.element:
		elem_mult = tune.elem_over
	elif CombatMath.OVERCOMES.get(defender.element, "") == element:
		elem_mult = tune.elem_under
	var raw: float = CombatMath.raw_damage(
		power,
		attacker.atk,
		defender.defense * (tune.sunder_keep if defender.sundered else 1.0),
		elem_mult,
		1.0 + float(stacks) * tune.res_per,
		attacker.realm_stat
	)
	if against_player:
		if (
			can_parry
			and sim_state.tick - defender.parry_tick <= tune.parry_window
			and defender.parry_tick >= 0
		):
			sim_state.enemy.apply_status("stagger", tune.stagger_ticks)
			return
		if targeting == "single" and defender.dodge_left > 0:
			return
		if defender.guarding:
			raw *= tune.guard_keep
	hurt(sim_state, defender, raw, against_player)


static func hurt(
	sim_state: CombatState, actor: CombatActor, amount: float, is_player: bool
) -> void:
	var left: float = amount
	if actor.shield > 0.0:
		var absorbed: float = minf(actor.shield, left)
		actor.shield -= absorbed
		left -= absorbed
	actor.hp = maxf(0.0, actor.hp - left)
	if is_player:
		sim_state.damage_taken += left


## Damage and statuses hit the target. Heal, shield, dispel, and resource help the caster.
static func apply_effects(
	sim_state: CombatState, content: ContentDB, target: CombatActor, effects: Variant
) -> void:
	if typeof(effects) != TYPE_ARRAY or (effects as Array).is_empty():
		return
	var caster: CombatActor = sim_state.enemy if target == sim_state.player else sim_state.player
	for row: Variant in effects:
		if typeof(row) != TYPE_DICTIONARY:
			continue
		var effect: Dictionary = row
		var amount: float = float(effect.get("amount", 0.0))
		var frac: float = float(effect.get("frac", 0.0))
		match str(effect.get("kind", "")):
			"damage":
				hurt(sim_state, target, amount + target.max_hp * frac, target == sim_state.player)
			"heal":
				caster.hp = minf(caster.max_hp, caster.hp + amount + caster.max_hp * frac)
			"shield":
				var cap: float = caster.max_hp * content.combat_float("shield_cap_frac", 0.5)
				caster.shield = minf(caster.shield + amount + caster.max_hp * frac, cap)
			"status":
				var status_id: String = str(effect.get("status", ""))
				target.apply_status(status_id, status_ticks(content, status_id))
			"dispel":
				caster.dispel()
			"resource":
				caster.qi = clampf(caster.qi + amount, 0.0, caster.max_qi)
				var drain: float = float(effect.get("drain", 0.0))
				target.qi = maxf(target.qi - drain, 0.0)


static func status_ticks(content: ContentDB, status_id: String) -> int:
	match status_id:
		"burn":
			return content.combat_int("status_burn_ticks", 40)
		"entangle":
			return content.combat_int("status_entangle_ticks", 30)
		"chill":
			return content.combat_int("status_chill_ticks", 30)
		"sunder":
			return content.combat_int("status_sunder_ticks", 40)
		_:
			return content.combat_int("status_stagger_ticks", 8)


static func pick_intent(
	sim_state: CombatState, content: ContentDB, enemy_record: Dictionary, rng: SimRng
) -> Dictionary:
	sim_state.intent_count += 1
	var ready: Array[Dictionary] = []
	var weights: Array[float] = []
	var intents: Variant = enemy_record.get("intents", [])
	if typeof(intents) != TYPE_ARRAY:
		return {}
	for row: Variant in intents:
		if typeof(row) != TYPE_DICTIONARY:
			continue
		var intent: Dictionary = row
		if not intent_ready(sim_state, intent):
			continue
		ready.append(intent)
		weights.append(float(maxi(int(intent.get("priority", 1)), 1)))
	if ready.is_empty():
		return {}
	var chosen: Dictionary = ready[rng.weighted_pick(weights)]
	sim_state.intent_id = str(chosen.get("id", ""))
	sim_state.telegraph_left = int(
		chosen.get("telegraph_ticks", content.combat_int("telegraph_ticks_default", 12))
	)
	return chosen


static func intent_ready(sim_state: CombatState, intent: Dictionary) -> bool:
	if intent.has("phase") and sim_state.phase < int(intent.get("phase", 1)):
		return false
	if intent.has("hp_below"):
		var ratio: float = (
			0.0 if sim_state.enemy.max_hp <= 0.0 else sim_state.enemy.hp / sim_state.enemy.max_hp
		)
		if ratio > float(intent.get("hp_below", 1.0)):
			return false
	if intent.has("every_n"):
		var every_n: int = int(intent.get("every_n", 1))
		if every_n > 0 and sim_state.intent_count % every_n != 0:
			return false
	return true


static func intent_by_id(enemy_record: Dictionary, intent_id: String) -> Dictionary:
	var intents: Variant = enemy_record.get("intents", [])
	if typeof(intents) != TYPE_ARRAY:
		return {}
	for row: Variant in intents:
		if typeof(row) == TYPE_DICTIONARY and str((row as Dictionary).get("id", "")) == intent_id:
			return row
	return {}


static func has_phases(enemy_record: Dictionary) -> bool:
	var phases: Variant = enemy_record.get("phases", [])
	return typeof(phases) == TYPE_ARRAY and not (phases as Array).is_empty()


static func update_phase(sim_state: CombatState, enemy_record: Dictionary) -> void:
	var phases: Variant = enemy_record.get("phases", [])
	if typeof(phases) != TYPE_ARRAY:
		return
	var ratio: float = (
		0.0 if sim_state.enemy.max_hp <= 0.0 else sim_state.enemy.hp / sim_state.enemy.max_hp
	)
	var next_phase: int = sim_state.phase
	for row: Variant in phases:
		if typeof(row) != TYPE_DICTIONARY:
			continue
		var phase: Dictionary = row
		if ratio <= float(phase.get("hp_below", 1.0)):
			next_phase = maxi(next_phase, int(phase.get("id", 1)))
	sim_state.phase = next_phase


static func roll_loot(
	sim_state: CombatState, content: ContentDB, rng: SimRng, enemy_record: Dictionary
) -> void:
	var table: Dictionary = content.loot_tables.get(str(enemy_record.get("loot_id", "")), {})
	var rolls: Variant = table.get("rolls", [])
	if typeof(rolls) != TYPE_ARRAY:
		return
	var weights: Array[float] = []
	var rows: Array = rolls
	for row: Variant in rows:
		if typeof(row) == TYPE_DICTIONARY:
			weights.append(float((row as Dictionary).get("weight", 0.0)))
		else:
			weights.append(0.0)
	if weights.is_empty():
		return
	var index: int = rng.weighted_pick(weights)
	if index < 0 or index >= rows.size() or typeof(rows[index]) != TYPE_DICTIONARY:
		return
	var picked: Dictionary = rows[index]
	sim_state.loot_item = str(picked.get("item", ""))
	var low: int = int(picked.get("min", 0))
	var high: int = int(picked.get("max", 0))
	sim_state.loot_amount = float(rng.randi_range(low, high))
