class_name CombatSim
extends RefCounted

## Deterministic 10 Hz duel. Commands in, ticks forward.

var state: CombatState = CombatState.new()
var _rng: SimRng
var _content: ContentDB
var _enemy_record: Dictionary = {}
var _intent: Dictionary = {}
var _intent_power: float = 0.0
var _intent_element: String = "wood"
var _intent_targeting: String = "single"
var _intent_effects: Variant = []
var _has_phases: bool = false
var _qi_regen: float = 0.002
var _guard_drain: float = 0.004
var _burn_frac: float = 0.003
var _basic_power: float = 8.0
var _enemy_basic_power: float = 8.0
var _basic_ticks: int = 10
var _entangle_mult: float = 1.3
var _max_fight: int = 1800
var _tune: CombatTune = CombatTune.new()


func _init(rng: SimRng, content: ContentDB) -> void:
	_rng = rng
	_content = content
	_qi_regen = content.combat_float("combat_qi_regen_per_s", 0.02) / 10.0
	_guard_drain = content.combat_float("guard_qi_drain_per_s", 0.04) / 10.0
	_burn_frac = content.combat_float("status_burn_hp_per_s", 0.03) / 10.0
	_basic_power = content.combat_float("basic_attack_power", 8.0)
	_enemy_basic_power = content.combat_float("enemy_basic_power", 8.0)
	_basic_ticks = content.combat_int("basic_attack_ticks", 10)
	_entangle_mult = 1.0 + content.combat_float("status_entangle_slow", 0.3)
	_max_fight = content.combat_int("max_fight_ticks", 1800)
	_tune.load_from(content)


func start(
	enemy_id: String,
	loadout: Array[String],
	realm_id: String = "body_tempering",
	assist: bool = false
) -> void:
	_tune.load_from(_content, assist)
	_enemy_record = _content.enemies.get(enemy_id, {})
	state = CombatState.new()
	state.enemy_id = enemy_id
	state.can_flee = not bool(_enemy_record.get("boss", false))
	state.rng_state = _rng.get_state()
	_fill_player(loadout, realm_id)
	_fill_enemy()
	_has_phases = typeof(_enemy_record.get("phases", [])) == TYPE_ARRAY
	_has_phases = _has_phases and not (_enemy_record.get("phases", []) as Array).is_empty()
	_refresh_intent()


func apply_command(kind: String, payload: Dictionary = {}) -> SimResult:
	var result: SimResult = SimResult.fail("error.unknown_command")
	if state.outcome != "ongoing":
		return result
	if state.player.staggered and kind != "guard_off":
		return result
	match kind:
		"guard_on":
			state.player.guarding = true
			result = SimResult.success()
		"guard_off":
			state.player.guarding = false
			result = SimResult.success()
		"parry":
			state.player.parry_tick = state.tick
			result = SimResult.success()
		"dodge":
			if state.player.dodge_cd <= 0:
				state.player.dodge_left = _tune.dodge_window
				state.player.dodge_cd = _content.combat_int("dodge_cooldown_ticks", 5)
				result = SimResult.success()
		"cast":
			result = _cast(str(payload.get("technique_id", "")))
		"flee":
			if state.can_flee:
				state.outcome = "fled"
				result = SimResult.success()
	return result


func tick() -> void:
	if state.outcome != "ongoing":
		return
	state.tick += 1
	_regen_and_guard()
	_tick_actor(state.player)
	_tick_actor(state.enemy)
	_try_basic(state.player, state.enemy, true)
	_try_basic(state.enemy, state.player, false)
	_advance_intent()
	if _has_phases:
		CombatHit.update_phase(state, _enemy_record)
	if state.player.resonance > 0:
		state.resonance_ticks += 1
	_check_end()


func snapshot() -> Dictionary:
	state.rng_state = _rng.get_state()
	return state.to_dict()


func restore(data: Dictionary) -> void:
	state.from_dict(data)
	_rng.set_state(state.rng_state)
	_enemy_record = _content.enemies.get(state.enemy_id, {})
	_intent = CombatHit.intent_by_id(_enemy_record, state.intent_id)
	_cache_intent()
	_has_phases = typeof(_enemy_record.get("phases", [])) == TYPE_ARRAY
	_has_phases = _has_phases and not (_enemy_record.get("phases", []) as Array).is_empty()


func current_intent() -> Dictionary:
	return _intent


func content() -> ContentDB:
	return _content


func _fill_player(loadout: Array[String], realm_id: String) -> void:
	var player: CombatActor = state.player
	player.id = "player"
	player.element = "wood"
	player.max_hp = _content.combat_float("player_hp", 120.0)
	player.hp = player.max_hp
	player.max_qi = _content.combat_float("player_qi", 50.0)
	player.qi = player.max_qi
	player.atk = _content.combat_float("player_atk", 18.0)
	player.defense = _content.combat_float("player_def", 10.0)
	player.realm_stat = CombatMath.realm_stat_mult(realm_id, _content)
	player.loadout = loadout.duplicate()


func _fill_enemy() -> void:
	var enemy: CombatActor = state.enemy
	enemy.id = state.enemy_id
	enemy.element = str(_enemy_record.get("element", "wood"))
	enemy.max_hp = float(_enemy_record.get("hp", 1.0))
	enemy.hp = enemy.max_hp
	enemy.max_qi = float(_enemy_record.get("qi", 0.0))
	enemy.qi = enemy.max_qi
	enemy.atk = float(_enemy_record.get("atk", 1.0))
	enemy.defense = float(_enemy_record.get("def", 1.0))
	enemy.realm_stat = CombatMath.realm_stat_mult(
		str(_enemy_record.get("realm_id", "body_tempering")), _content
	)


func _cast(technique_id: String) -> SimResult:
	if not state.player.loadout.has(technique_id):
		return SimResult.fail("error.unknown_command")
	var tech: Dictionary = _content.techniques.get(technique_id, {})
	if tech.is_empty() or int(state.player.cooldowns.get(technique_id, 0)) > 0:
		return SimResult.fail("error.unknown_command")
	var cost: float = float(tech.get("qi_cost", 0.0))
	if state.player.qi < cost:
		return SimResult.fail("error.unknown_command")
	state.player.qi -= cost
	var cooldown: int = int(tech.get("cooldown_ticks", 0))
	if state.player.chilled:
		var chill: float = 1.0 + _content.combat_float("status_chill_cooldown", 0.25)
		cooldown = int(ceil(float(cooldown) * chill))
	cooldown = int(ceil(float(cooldown) * state.player.cooldown_mult))
	state.player.cooldowns[technique_id] = cooldown
	var element: String = str(tech.get("element", "wood"))
	state.player.resonance = CombatMath.next_resonance(
		state.player.last_element, state.player.resonance, element, _content
	)
	state.player.last_element = element
	CombatHit.deal(
		state,
		_content,
		state.player,
		state.enemy,
		float(tech.get("power", 0.0)),
		element,
		str(tech.get("targeting", "single")),
		false,
		true
	)
	CombatHit.apply_effects(state, _content, state.enemy, tech.get("effects", []))
	_check_end()
	return SimResult.success()


func _regen_and_guard() -> void:
	state.player.qi = minf(state.player.max_qi, state.player.qi + state.player.max_qi * _qi_regen)
	if not state.player.guarding:
		return
	state.player.qi = maxf(0.0, state.player.qi - state.player.max_qi * _guard_drain)
	if state.player.qi <= 0.0:
		state.player.guarding = false


func _tick_actor(actor: CombatActor) -> void:
	if actor.dodge_left > 0:
		actor.dodge_left -= 1
	if actor.dodge_cd > 0:
		actor.dodge_cd -= 1
	if actor.basic_cd > 0:
		actor.basic_cd -= 1
	if not actor.cooldowns.is_empty():
		for key: String in actor.cooldowns:
			var left: int = actor.cooldowns[key]
			if left > 0:
				actor.cooldowns[key] = left - 1
	if actor.statuses.is_empty():
		return
	var i: int = 0
	while i < actor.statuses.size():
		var row: Dictionary = actor.statuses[i]
		var ticks: int = int(row.get("ticks", 0)) - 1
		row["ticks"] = ticks
		if str(row.get("id", "")) == "burn":
			CombatHit.hurt(state, actor, actor.max_hp * _burn_frac, actor == state.player)
		if ticks <= 0:
			actor.clear_flag(str(row.get("id", "")))
			actor.statuses.remove_at(i)
		else:
			i += 1


func _try_basic(attacker: CombatActor, defender: CombatActor, from_player: bool) -> void:
	if attacker.staggered or attacker.basic_cd > 0:
		return
	var interval: int = _basic_ticks
	if attacker.entangled:
		interval = int(ceil(float(interval) * _entangle_mult))
	attacker.basic_cd = interval
	CombatHit.deal_fast(
		state,
		attacker,
		defender,
		_basic_power if from_player else _enemy_basic_power,
		attacker.element,
		"single",
		not from_player,
		false,
		_tune,
		false
	)


func _advance_intent() -> void:
	if state.enemy.staggered or state.telegraph_left <= 0:
		return
	state.telegraph_left -= 1
	if state.telegraph_left > 0:
		return
	if not _intent.is_empty():
		CombatHit.deal_fast(
			state,
			state.enemy,
			state.player,
			_intent_power,
			_intent_element,
			_intent_targeting,
			true,
			false,
			_tune,
			true
		)
		CombatHit.apply_effects(state, _content, state.player, _intent_effects)
	if state.enemy.hp > 0.0 and state.player.hp > 0.0:
		_refresh_intent()


func _check_end() -> void:
	if state.outcome != "ongoing":
		return
	if state.enemy.hp <= 0.0:
		state.outcome = "victory"
		CombatHit.roll_loot(state, _content, _rng, _enemy_record)
	elif state.player.hp <= 0.0:
		state.outcome = "defeat"
	elif state.tick >= _max_fight:
		state.outcome = "defeat"


func _refresh_intent() -> void:
	_intent = CombatHit.pick_intent(state, _content, _enemy_record, _rng)
	_cache_intent()


func _cache_intent() -> void:
	_intent_power = float(_intent.get("power", 0.0))
	_intent_element = str(_intent.get("element", state.enemy.element))
	_intent_targeting = str(_intent.get("targeting", "single"))
	_intent_effects = _intent.get("effects", [])
