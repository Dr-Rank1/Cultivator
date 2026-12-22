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
	if timing_assist:
		parry_window += content.combat_int("timing_assist_parry_bonus", 2)
		dodge_window += content.combat_int("timing_assist_dodge_bonus", 2)
