class_name RealmPersist
extends RefCounted

## Save and load Secret Realm fields on GameState.


static func write(state: GameState) -> Dictionary:
	return {
		"dao_insight": state.dao_insight,
		"realm_tier_cleared": state.realm_tier_cleared,
		"realm_run": state.realm_run.duplicate(true),
	}


static func read(state: GameState, data: Dictionary) -> void:
	state.dao_insight = float(data.get("dao_insight", 0.0))
	state.realm_tier_cleared = int(data.get("realm_tier_cleared", 0))
	var raw: Variant = data.get("realm_run", {})
	if typeof(raw) == TYPE_DICTIONARY:
		state.realm_run = (raw as Dictionary).duplicate(true)
	else:
		state.realm_run = {}
