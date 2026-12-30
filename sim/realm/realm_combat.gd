class_name RealmCombat
extends RefCounted

## Apply run relics and floor scaling to a live duel.


static func apply(combat: CombatSim, state: GameState, content: ContentDB) -> void:
	if combat == null or state.realm_run.is_empty():
		return
	if str(state.realm_run.get("phase", "")) != "fight":
		return
	var totals: Dictionary = RelicStack.totals(state, content)
	combat.state.player.atk *= float(content.secret_tuning.get("player_atk_mult", 1.8))
	combat.state.player.atk *= float(totals.get("atk", 1.0))
	combat.state.player.max_hp *= float(content.secret_tuning.get("player_hp_mult", 2.6))
	combat.state.player.max_hp *= float(totals.get("hp", 1.0))
	var ratio: float = clampf(float(state.realm_run.get("hp_ratio", 1.0)), 0.05, 1.0)
	combat.state.player.hp = combat.state.player.max_hp * ratio
	combat.state.player.cooldown_mult *= float(totals.get("cooldown", 1.0))
	var node: Dictionary = RealmNodes.current(state)
	var kind: String = str(node.get("kind", "combat"))
	var tier: int = int(state.realm_run.get("tier", 1))
	var hp_mult: float = float(content.secret_tuning.get("tier%d_hp" % tier, 1.0))
	var atk_mult: float = float(content.secret_tuning.get("tier%d_atk" % tier, 1.0))
	if kind == "elite":
		hp_mult *= float(content.secret_tuning.get("elite_hp", 1.25))
		atk_mult *= float(content.secret_tuning.get("elite_atk", 1.15))
	elif kind == "boss":
		hp_mult *= float(content.secret_tuning.get("boss_hp", 1.55))
		atk_mult *= float(content.secret_tuning.get("boss_atk", 1.28))
	_normalize(combat, state, content, kind == "boss")
	combat.state.enemy.max_hp *= hp_mult
	combat.state.enemy.hp = combat.state.enemy.max_hp
	combat.state.enemy.atk *= atk_mult * float(totals.get("taken", 1.0))


## Pulls every foe toward one strength for the runner's realm, keeping some character.
static func _normalize(combat: CombatSim, state: GameState, content: ContentDB, boss: bool) -> void:
	var tune: Dictionary = content.secret_tuning
	var enemy: CombatActor = combat.state.enemy
	var prefix: String = "norm_boss_" if boss else "norm_"
	var keep: float = float(tune.get("norm_keep", 0.25))
	var scale: float = CombatMath.realm_stat_mult(state.realm_id, content)
	var base: float = CombatMath.realm_stat_mult(str(tune.get("unlock_realm", "")), content)
	var own_hp: float = enemy.max_hp * scale / maxf(enemy.realm_stat, 0.01)
	var hp: float = float(tune.get(prefix + "hp", 300.0)) * scale / maxf(base, 0.01)
	enemy.max_hp = lerpf(hp, own_hp, keep)
	enemy.atk = lerpf(float(tune.get(prefix + "atk", 12.0)), enemy.atk, keep)
	enemy.defense = lerpf(float(tune.get(prefix + "def", 8.0)), enemy.defense, keep)
	enemy.realm_stat = scale


## Keeps the live duel inside the run, so a closed app resumes it mid-fight.
static func keep(combat: CombatSim, state: GameState, auto: bool) -> void:
	if combat == null or not RealmFlow.in_fight(state):
		return
	if combat.state.enemy_id != state.pending_fight:
		return
	var snap: Dictionary = combat.snapshot()
	# JSON numbers lose the low bits of a 64-bit generator state.
	snap["rng_state"] = str(snap["rng_state"])
	(snap["player"] as Dictionary)["atk"] = combat.state.player.atk / combat.tune().auto_applied
	snap["auto"] = auto
	state.realm_run["duel"] = snap


## Puts a kept duel back into a freshly started one. Returns whether auto-battle was on.
static func resume(combat: CombatSim, state: GameState, content: ContentDB) -> bool:
	if not RealmFlow.in_fight(state):
		return false
	var raw: Variant = state.realm_run.get("duel", {})
	if typeof(raw) != TYPE_DICTIONARY or not _fits(raw, combat, content):
		return false
	var snap: Dictionary = (raw as Dictionary).duplicate(true)
	snap["rng_state"] = str(snap.get("rng_state", "0")).to_int()
	combat.restore(snap)
	combat.state.player.guarding = false
	return bool(snap.get("auto", false))


static func _fits(snap: Dictionary, combat: CombatSim, content: ContentDB) -> bool:
	if str(snap.get("enemy_id", "")) != combat.state.enemy_id:
		return false
	if str(snap.get("outcome", "")) not in ["ongoing", "victory", "defeat", "fled"]:
		return false
	var record: Dictionary = content.enemies.get(combat.state.enemy_id, {})
	if CombatHit.intent_by_id(record, str(snap.get("intent_id", ""))).is_empty():
		return false
	for side: String in ["player", "enemy"]:
		var actor: Variant = snap.get(side, {})
		if (
			typeof(actor) != TYPE_DICTIONARY
			or float((actor as Dictionary).get("max_hp", 0.0)) <= 0.0
		):
			return false
	var loadout: Variant = (snap["player"] as Dictionary).get("loadout", [])
	if typeof(loadout) != TYPE_ARRAY or (loadout as Array).is_empty():
		return false
	return (loadout as Array).all(
		func(tech_id: Variant) -> bool: return content.techniques.has(str(tech_id))
	)
