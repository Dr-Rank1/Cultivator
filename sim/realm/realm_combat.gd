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
