class_name TribulationResolve
extends RefCounted

## Applies Ascend, Wounded, or Failed. Never deletes the save.


static func apply(state: GameState, content: ContentDB, outcome: String) -> void:
	state.tribulation = {}
	match outcome:
		"ascend":
			_ascend(state, content)
		"wounded":
			_wound(state)
			_grant_insight(state, content)
		_:
			_fail(state, content)
			_grant_insight(state, content)


static func _ascend(state: GameState, content: ContentDB) -> void:
	var next_id: String = content.next_realm_id(state.realm_id)
	if next_id == "":
		return
	state.realm_id = next_id
	state.stage_index = 0
	if state.injured:
		Achievements.mark(state, "healed")
	state.injured = false
	state.lifespan_years += content.lifespan_add(next_id)
	state.qi = 0.0
	Loadout.grant_realm(state, content)


static func _wound(state: GameState) -> void:
	state.stage_index = maxi(state.stage_index - 1, 0)
	state.injured = true


static func _fail(state: GameState, content: ContentDB) -> void:
	var frac: float = content.trib_float("tribulation_fail_qi_frac", 0.35)
	state.qi = maxf(state.qi * (1.0 - frac), 0.0)
	var loss: float = content.trib_float("tribulation_fail_insight", 6.0)
	state.insight = maxf(state.insight - loss, 0.0)


static func _grant_insight(state: GameState, content: ContentDB) -> void:
	var gain: int = content.trib_int("tribulation_insight_per_fail", 5)
	var cap: int = content.trib_int("tribulation_insight_cap", 25)
	state.tribulation_insight = mini(state.tribulation_insight + gain, cap)
