class_name GameState
extends RefCounted

## Typed, serializable snapshot of a life. Prompt 4 keeps a trivial tick state.

const SAVE_VERSION: int = 1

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


func to_dict() -> Dictionary:
	return {
		"save_version": save_version,
		"seed": seed,
		"rng_state": rng_state,
		"tick": tick,
		"game_seconds": game_seconds,
		"last_unix": last_unix,
		"qi": qi,
		"realm_id": realm_id,
		"stage_index": stage_index,
	}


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
	return state
