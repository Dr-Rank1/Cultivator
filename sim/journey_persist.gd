class_name JourneyPersist
extends RefCounted

## Save fields for the loadout, per-life journey records, and legacy counters.


static func write(state: GameState) -> Dictionary:
	return {
		"foundation_pills": state.foundation_pills,
		"core_pills": state.core_pills,
		"nascent_pills": state.nascent_pills,
		"talismans": state.talismans,
		"artifact_charges": state.artifact_charges,
		"loadout": state.loadout.duplicate(),
		"journey": state.journey.duplicate(true),
	}


static func read(state: GameState, data: Dictionary) -> void:
	state.foundation_pills = int(data.get("foundation_pills", 0))
	state.core_pills = int(data.get("core_pills", 0))
	state.nascent_pills = int(data.get("nascent_pills", 0))
	state.talismans = int(data.get("talismans", 0))
	state.artifact_charges = int(data.get("artifact_charges", 0))
	state.loadout = []
	var raw: Variant = data.get("loadout", [])
	if typeof(raw) == TYPE_ARRAY:
		for item: Variant in raw:
			state.loadout.append(str(item))
	var journey: Variant = data.get("journey", {})
	state.journey = (
		(journey as Dictionary).duplicate(true) if typeof(journey) == TYPE_DICTIONARY else {}
	)


## One named record inside the journey, created on first use.
static func part(state: GameState, key: String) -> Dictionary:
	var raw: Variant = state.journey.get(key, null)
	if typeof(raw) != TYPE_DICTIONARY:
		state.journey[key] = {}
	return state.journey[key]


static func migrate_v5(payload: Dictionary) -> Dictionary:
	var next: Dictionary = payload.duplicate(true)
	next["save_version"] = 6
	next["loadout"] = []
	next["journey"] = {}
	# v6 raised the base bag from 24 to 160 slots. Bought upgrades are kept.
	next["bag_capacity"] = int(next.get("bag_capacity", 24)) + 136
	return next
