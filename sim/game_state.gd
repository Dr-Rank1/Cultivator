class_name GameState
extends RefCounted

## Typed, serializable snapshot of a life.

const SAVE_VERSION: int = 5

var save_version: int = SAVE_VERSION
var seed: int = 1
var rng_state: int = 0
var tick: int = 0
var game_seconds: float = 0.0
var last_unix: float = 0.0
var qi: float = 0.0
var realm_id: String = "body_tempering"
var stage_index: int = 0
var recovery_key: String = ""
var life_started: bool = false
var cultivator_name: String = ""
var origin_id: String = ""
var pending_origin: String = ""
var root_tier: String = ""
var root_weights: Array[int] = [0, 0, 0, 0, 0]
var root_primary: String = "wood"
var rerolls_left: int = 3
var insight: float = 0.0
var stones: float = 0.0
var herbs: float = 0.0
var contribution: float = 0.0
var karma: float = 0.0
var hp_bonus: float = 0.0
var atk_bonus: float = 0.0
var age_years: float = 0.0
var lifespan_years: float = 80.0
var dead: bool = false
var breath_phase: float = 0.0
var breath_combo: int = 0
var seclusion_remaining: float = 0.0
var spirit_array_bonus: float = 0.0
var dao_qi_bonus: float = 0.0
var pill_qi_mult: float = 1.0
var harmony_mult: float = 1.0
var dao_seclusion_cap: bool = false
var dao_heart: float = 50.0
var tribulation_insight: int = 0
var injured: bool = false
var foundation_pills: int = 0
var core_pills: int = 0
var nascent_pills: int = 0
var talismans: int = 0
var artifact_charges: int = 0
var tribulation: Dictionary = {}
var flags: Dictionary = {}
var bestiary: Dictionary = {}
var node_ready_at: Dictionary = {}
var region_progress: Dictionary = {}
var completed_events: Dictionary = {}
var wander_on: bool = false
var wander_accum: float = 0.0
var known_techniques: Array[String] = ["basic_strike"]
var pending_fight: String = ""
var pending_node: String = ""
var inventory: Dictionary = {}
var bag_capacity: int = 24
var toxicity: float = 0.0
var alchemy_unlocked: bool = false
var alchemy_skill: float = 0.0
var furnace_recipe: String = ""
var furnace_left_s: float = 0.0
var furnace_quality: String = ""
var pill_qi_left_s: float = 0.0
var owned_artifacts: Array[Dictionary] = []
var equipped: Dictionary = {}
var artifact_seq: int = 0
var cave_ranks: Dictionary = {}
var cave_queue: Array[Dictionary] = []
var garden_plots: Array[Dictionary] = []
var furnace_recipe_b: String = ""
var furnace_left_b: float = 0.0
var furnace_quality_b: String = ""
var cave_notice: String = ""
var technique_mastery: Dictionary = {}
var sect_id: String = ""
var sect_rank: int = 0
var sect_board: Array[String] = []
var sect_board_roll: int = 0
var sect_mission: String = ""
var sect_mission_left_s: float = 0.0
var sect_rival_done: int = 0
var pending_rival: bool = false
var dao_insight: float = 0.0
var realm_tier_cleared: int = 0
var realm_run: Dictionary = {}
var dao_nodes: Array[String] = []
var achievements: Dictionary = {}
var last_life: Dictionary = {}
var mandates: Dictionary = {}
var tutorial_step: int = 0
var tutorial_done: bool = false
var hints_seen: Dictionary = {}
var lives_lived: int = 0
var codex: Dictionary = {}
var dao_hp_bonus: float = 0.0
var dao_atk_bonus: float = 0.0
var mandate_tz: int = 0
var breath_count: int = 0
var break_count: int = 0
var unlocked_origins: Array[String] = []


func to_dict() -> Dictionary:
	var payload: Dictionary = {
		"save_version": save_version,
		"seed": seed,
		"rng_state": rng_state,
		"tick": tick,
		"game_seconds": game_seconds,
		"last_unix": last_unix,
		"qi": qi,
		"realm_id": realm_id,
		"stage_index": stage_index,
		"life_started": life_started,
		"cultivator_name": cultivator_name,
		"origin_id": origin_id,
		"pending_origin": pending_origin,
		"root_tier": root_tier,
		"root_weights": root_weights.duplicate(),
		"root_primary": root_primary,
		"rerolls_left": rerolls_left,
		"insight": insight,
		"stones": stones,
		"herbs": herbs,
		"contribution": contribution,
		"karma": karma,
		"hp_bonus": hp_bonus,
		"atk_bonus": atk_bonus,
		"age_years": age_years,
		"lifespan_years": lifespan_years,
		"dead": dead,
		"breath_phase": breath_phase,
		"breath_combo": breath_combo,
		"seclusion_remaining": seclusion_remaining,
		"spirit_array_bonus": spirit_array_bonus,
		"dao_qi_bonus": dao_qi_bonus,
		"pill_qi_mult": pill_qi_mult,
		"harmony_mult": harmony_mult,
		"dao_seclusion_cap": dao_seclusion_cap,
		"dao_heart": dao_heart,
		"tribulation_insight": tribulation_insight,
		"injured": injured,
		"foundation_pills": foundation_pills,
		"core_pills": core_pills,
		"nascent_pills": nascent_pills,
		"talismans": talismans,
		"artifact_charges": artifact_charges,
		"tribulation": tribulation.duplicate(true),
		"flags": flags.duplicate(true),
		"bestiary": bestiary.duplicate(true),
		"node_ready_at": node_ready_at.duplicate(true),
		"region_progress": region_progress.duplicate(true),
		"completed_events": completed_events.duplicate(true),
		"wander_on": wander_on,
		"wander_accum": wander_accum,
		"known_techniques": known_techniques.duplicate(),
		"pending_fight": pending_fight,
		"pending_node": pending_node,
		"inventory": inventory.duplicate(true),
		"bag_capacity": bag_capacity,
		"toxicity": toxicity,
		"alchemy_unlocked": alchemy_unlocked,
		"alchemy_skill": alchemy_skill,
		"furnace_recipe": furnace_recipe,
		"furnace_left_s": furnace_left_s,
		"furnace_quality": furnace_quality,
		"pill_qi_left_s": pill_qi_left_s,
		"owned_artifacts": owned_artifacts.duplicate(true),
		"equipped": equipped.duplicate(true),
		"artifact_seq": artifact_seq,
	}
	payload.merge(CavePersist.write(self))
	payload.merge(RealmPersist.write(self))
	payload.merge(MetaPersist.write(self))
	return payload


static func from_dict(data: Dictionary) -> GameState:
	var state: GameState = GameState.new()
	state.save_version = int(data.get("save_version", SAVE_VERSION))
	state.seed = int(data.get("seed", 1))
	state.rng_state = int(data.get("rng_state", 0))
	state.tick = int(data.get("tick", 0))
	state.game_seconds = float(data.get("game_seconds", 0.0))
	state.last_unix = float(data.get("last_unix", 0.0))
	state.qi = float(data.get("qi", 0.0))
	state.realm_id = str(data.get("realm_id", "body_tempering"))
	state.stage_index = int(data.get("stage_index", 0))
	state.life_started = bool(data.get("life_started", false))
	state.cultivator_name = str(data.get("cultivator_name", ""))
	state.origin_id = str(data.get("origin_id", ""))
	state.pending_origin = str(data.get("pending_origin", ""))
	state.root_tier = str(data.get("root_tier", ""))
	state.root_weights = _read_weights(data.get("root_weights", []))
	state.root_primary = str(data.get("root_primary", "wood"))
	state.rerolls_left = int(data.get("rerolls_left", 3))
	state.insight = float(data.get("insight", 0.0))
	state.stones = float(data.get("stones", 0.0))
	state.herbs = float(data.get("herbs", 0.0))
	state.contribution = float(data.get("contribution", 0.0))
	state.karma = float(data.get("karma", 0.0))
	state.hp_bonus = float(data.get("hp_bonus", 0.0))
	state.atk_bonus = float(data.get("atk_bonus", 0.0))
	state.age_years = float(data.get("age_years", 0.0))
	state.lifespan_years = float(data.get("lifespan_years", 80.0))
	state.dead = bool(data.get("dead", false))
	state.breath_phase = float(data.get("breath_phase", 0.0))
	state.breath_combo = int(data.get("breath_combo", 0))
	state.seclusion_remaining = float(data.get("seclusion_remaining", 0.0))
	state.spirit_array_bonus = float(data.get("spirit_array_bonus", 0.0))
	state.dao_qi_bonus = float(data.get("dao_qi_bonus", 0.0))
	state.pill_qi_mult = float(data.get("pill_qi_mult", 1.0))
	state.harmony_mult = float(data.get("harmony_mult", 1.0))
	state.dao_seclusion_cap = bool(data.get("dao_seclusion_cap", false))
	state.dao_heart = float(data.get("dao_heart", 50.0))
	state.tribulation_insight = int(data.get("tribulation_insight", 0))
	state.injured = bool(data.get("injured", false))
	state.foundation_pills = int(data.get("foundation_pills", 0))
	state.core_pills = int(data.get("core_pills", 0))
	state.nascent_pills = int(data.get("nascent_pills", 0))
	state.talismans = int(data.get("talismans", 0))
	state.artifact_charges = int(data.get("artifact_charges", 0))
	var trib_raw: Variant = data.get("tribulation", {})
	if typeof(trib_raw) == TYPE_DICTIONARY:
		state.tribulation = (trib_raw as Dictionary).duplicate(true)
	state.flags = _read_dict(data.get("flags", {}))
	state.bestiary = _read_dict(data.get("bestiary", {}))
	state.node_ready_at = _read_dict(data.get("node_ready_at", {}))
	state.region_progress = _read_dict(data.get("region_progress", {}))
	state.completed_events = _read_dict(data.get("completed_events", {}))
	state.wander_on = bool(data.get("wander_on", false))
	state.wander_accum = float(data.get("wander_accum", 0.0))
	state.known_techniques = _read_strings(data.get("known_techniques", ["basic_strike"]))
	state.pending_fight = str(data.get("pending_fight", ""))
	state.pending_node = str(data.get("pending_node", ""))
	state.inventory = _read_dict(data.get("inventory", {}))
	state.bag_capacity = int(data.get("bag_capacity", 24))
	state.toxicity = float(data.get("toxicity", 0.0))
	state.alchemy_unlocked = bool(data.get("alchemy_unlocked", false))
	state.alchemy_skill = float(data.get("alchemy_skill", 0.0))
	state.furnace_recipe = str(data.get("furnace_recipe", ""))
	state.furnace_left_s = float(data.get("furnace_left_s", 0.0))
	state.furnace_quality = str(data.get("furnace_quality", ""))
	state.pill_qi_left_s = float(data.get("pill_qi_left_s", 0.0))
	state.owned_artifacts = _read_artifacts(data.get("owned_artifacts", []))
	state.equipped = _read_dict(data.get("equipped", {}))
	state.artifact_seq = int(data.get("artifact_seq", 0))
	CavePersist.read(state, data)
	RealmPersist.read(state, data)
	MetaPersist.read(state, data)
	ItemBag.migrate_legacy(state)
	return state


static func _read_dict(raw: Variant) -> Dictionary:
	if typeof(raw) != TYPE_DICTIONARY:
		return {}
	return (raw as Dictionary).duplicate(true)


static func _read_strings(raw: Variant) -> Array[String]:
	var values: Array[String] = []
	if typeof(raw) != TYPE_ARRAY:
		return ["basic_strike"]
	for item: Variant in raw:
		values.append(str(item))
	if values.is_empty():
		values.append("basic_strike")
	return values


static func _read_artifacts(raw: Variant) -> Array[Dictionary]:
	var rows: Array[Dictionary] = []
	if typeof(raw) != TYPE_ARRAY:
		return rows
	for item: Variant in raw:
		if typeof(item) == TYPE_DICTIONARY:
			rows.append((item as Dictionary).duplicate(true))
	return rows


static func _read_weights(raw: Variant) -> Array[int]:
	var weights: Array[int] = [0, 0, 0, 0, 0]
	if typeof(raw) != TYPE_ARRAY:
		return weights
	var values: Array = raw
	for i: int in mini(values.size(), 5):
		weights[i] = int(values[i])
	return weights
