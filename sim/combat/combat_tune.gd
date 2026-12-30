class_name CombatTune
extends RefCounted

## Cached combat tunables so the tick loop does not re-read JSON keys.

var elem_over: float = 1.5
var elem_under: float = 0.75
var elem_neutral: float = 1.0
var res_per: float = 0.1
var guard_keep: float = 0.4
var parry_window: int = 2
var dodge_window: int = 3
var stagger_ticks: int = 8
var sunder_keep: float = 0.8
var qi_regen: float = 0.002
var guard_drain: float = 0.004
var dodge_cd: int = 5
var auto_boost: float = 1.0
var auto_applied: float = 1.0


func load_from(content: ContentDB, timing_assist: bool = false) -> void:
	elem_over = content.combat_float("elem_overcome", 1.5)
	elem_under = content.combat_float("elem_overcome_by", 0.75)
	elem_neutral = content.combat_float("elem_neutral", 1.0)
	res_per = content.combat_float("resonance_per_stack", 0.1)
	guard_keep = 1.0 - content.combat_float("guard_reduction", 0.6)
	parry_window = content.combat_int("parry_window_ticks", 2)
	dodge_window = content.combat_int("dodge_window_ticks", 3)
	stagger_ticks = content.combat_int("parry_stagger_ticks", 8)
	sunder_keep = 1.0 - content.combat_float("status_sunder_def", 0.2)
	qi_regen = content.combat_float("combat_qi_regen_per_s", 0.02) / 10.0
	guard_drain = content.combat_float("guard_qi_drain_per_s", 0.04) / 10.0
	dodge_cd = content.combat_int("dodge_cooldown_ticks", 5)
	auto_boost = 1.0
	auto_applied = 1.0
	if timing_assist:
		parry_window += content.combat_int("timing_assist_parry_bonus", 2)
		dodge_window += content.combat_int("timing_assist_dodge_bonus", 2)


func apply_dao(state: GameState, content: ContentDB) -> void:
	qi_regen *= 1.0 + DaoTree.bonus(state, content, "combat_qi")
	guard_drain *= 1.0 + DaoTree.bonus(state, content, "guard_drain")
	parry_window += int(DaoTree.bonus(state, content, "parry_ticks"))
	dodge_cd = maxi(dodge_cd + int(DaoTree.bonus(state, content, "dodge_cd")), 1)
	var target: float = DaoTree.bonus(state, content, "auto_eff")
	if target > 0.0:
		auto_boost = target / content.combat_float("auto_battle_efficiency", 0.7)


## Scales attack only while auto-battle drives the duel.
func set_auto(player: CombatActor, on: bool) -> void:
	var want: float = auto_boost if on else 1.0
	if want == auto_applied:
		return
	player.atk *= want / auto_applied
	auto_applied = want
