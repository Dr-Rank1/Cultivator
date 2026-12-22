class_name CombatState
extends RefCounted

## Serializable duel snapshot.

var tick: int = 0
var outcome: String = "ongoing"
var enemy_id: String = ""
var intent_id: String = ""
var telegraph_left: int = 0
var intent_count: int = 0
var phase: int = 1
var can_flee: bool = true
var damage_taken: float = 0.0
var resonance_ticks: int = 0
var rng_state: int = 0
var loot_item: String = ""
var loot_amount: float = 0.0
var player: CombatActor = CombatActor.new()
var enemy: CombatActor = CombatActor.new()


func to_dict() -> Dictionary:
	return {
		"tick": tick,
		"outcome": outcome,
		"enemy_id": enemy_id,
		"intent_id": intent_id,
		"telegraph_left": telegraph_left,
		"intent_count": intent_count,
		"phase": phase,
		"can_flee": can_flee,
		"damage_taken": damage_taken,
		"resonance_ticks": resonance_ticks,
		"rng_state": rng_state,
		"loot_item": loot_item,
		"loot_amount": loot_amount,
		"player": player.to_dict(),
		"enemy": enemy.to_dict(),
	}


func from_dict(data: Dictionary) -> void:
	tick = int(data.get("tick", 0))
	outcome = str(data.get("outcome", "ongoing"))
	enemy_id = str(data.get("enemy_id", ""))
	intent_id = str(data.get("intent_id", ""))
	telegraph_left = int(data.get("telegraph_left", 0))
	intent_count = int(data.get("intent_count", 0))
	phase = int(data.get("phase", 1))
	can_flee = bool(data.get("can_flee", true))
	damage_taken = float(data.get("damage_taken", 0.0))
	resonance_ticks = int(data.get("resonance_ticks", 0))
	rng_state = int(data.get("rng_state", 0))
	loot_item = str(data.get("loot_item", ""))
	loot_amount = float(data.get("loot_amount", 0.0))
	var player_data: Variant = data.get("player", {})
	if typeof(player_data) == TYPE_DICTIONARY:
		player.from_dict(player_data)
	var enemy_data: Variant = data.get("enemy", {})
	if typeof(enemy_data) == TYPE_DICTIONARY:
		enemy.from_dict(enemy_data)
