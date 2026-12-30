class_name TribulationState
extends RefCounted

## Serializable tribulation snapshot.

var tick: int = 0
var act: int = 1
var acts: int = 1
var phase: String = "telegraph"
var wave_index: int = 0
var waves_total: int = 3
var telegraph_left: int = 0
var telegraph_max: int = 0
var struck_lanes: Array[int] = []
var guard_left: Array[int] = [0, 0, 0]
var shield: float = 1.0
var waves_guarded: int = 0
var heart_index: int = 0
var heart_passed: int = 0
var last_heart_ok: bool = false
var act3_debuff: int = 0
var absorb_tick: int = 0
var holding: bool = false
var absorb_grade: String = ""
var score: float = 0.0
var outcome: String = "ongoing"
var realm_id: String = "body_tempering"
var tier_id: String = "steady"
var rng_state: int = 0
var dao_heart: float = 50.0
var karma: float = 0.0
var window: int = 8
var rescue: float = 0.0
var near_miss: bool = false
var last_wave_ok: bool = false
var patterns: Array = []


func to_dict() -> Dictionary:
	return {
		"tick": tick,
		"act": act,
		"acts": acts,
		"phase": phase,
		"wave_index": wave_index,
		"waves_total": waves_total,
		"telegraph_left": telegraph_left,
		"telegraph_max": telegraph_max,
		"struck_lanes": struck_lanes.duplicate(),
		"guard_left": guard_left.duplicate(),
		"shield": shield,
		"waves_guarded": waves_guarded,
		"heart_index": heart_index,
		"heart_passed": heart_passed,
		"last_heart_ok": last_heart_ok,
		"act3_debuff": act3_debuff,
		"absorb_tick": absorb_tick,
		"holding": holding,
		"absorb_grade": absorb_grade,
		"score": score,
		"outcome": outcome,
		"realm_id": realm_id,
		"tier_id": tier_id,
		"rng_state": rng_state,
		"dao_heart": dao_heart,
		"karma": karma,
		"window": window,
		"rescue": rescue,
		"near_miss": near_miss,
		"last_wave_ok": last_wave_ok,
		"patterns": patterns.duplicate(true),
	}


func from_dict(data: Dictionary) -> void:
	tick = int(data.get("tick", 0))
	act = int(data.get("act", 1))
	acts = int(data.get("acts", 1))
	phase = str(data.get("phase", "telegraph"))
	wave_index = int(data.get("wave_index", 0))
	waves_total = int(data.get("waves_total", 3))
	telegraph_left = int(data.get("telegraph_left", 0))
	telegraph_max = int(data.get("telegraph_max", 0))
	struck_lanes = _read_ints(data.get("struck_lanes", []))
	guard_left = _read_guards(data.get("guard_left", []))
	shield = float(data.get("shield", 1.0))
	waves_guarded = int(data.get("waves_guarded", 0))
	heart_index = int(data.get("heart_index", 0))
	heart_passed = int(data.get("heart_passed", 0))
	last_heart_ok = bool(data.get("last_heart_ok", false))
	act3_debuff = int(data.get("act3_debuff", 0))
	absorb_tick = int(data.get("absorb_tick", 0))
	holding = bool(data.get("holding", false))
	absorb_grade = str(data.get("absorb_grade", ""))
	score = float(data.get("score", 0.0))
	outcome = str(data.get("outcome", "ongoing"))
	realm_id = str(data.get("realm_id", "body_tempering"))
	tier_id = str(data.get("tier_id", "steady"))
	rng_state = int(data.get("rng_state", 0))
	dao_heart = float(data.get("dao_heart", 50.0))
	karma = float(data.get("karma", 0.0))
	window = int(data.get("window", 8))
	rescue = float(data.get("rescue", 0.0))
	near_miss = bool(data.get("near_miss", false))
	last_wave_ok = bool(data.get("last_wave_ok", false))
	var raw_patterns: Variant = data.get("patterns", [])
	patterns = raw_patterns if typeof(raw_patterns) == TYPE_ARRAY else []


static func _read_ints(raw: Variant) -> Array[int]:
	var values: Array[int] = []
	if typeof(raw) != TYPE_ARRAY:
		return values
	for item: Variant in raw:
		values.append(int(item))
	return values


static func _read_guards(raw: Variant) -> Array[int]:
	var values: Array[int] = [0, 0, 0]
	if typeof(raw) != TYPE_ARRAY:
		return values
	var items: Array = raw
	for i: int in mini(items.size(), 3):
		values[i] = int(items[i])
	return values
