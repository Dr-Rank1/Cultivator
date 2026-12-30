class_name DaoInfo
extends RefCounted

## What the Dao Tree screen shows about one node.

const PERCENT: Array[String] = [
	"qi_gain",
	"harmony",
	"hp",
	"atk",
	"combat_qi",
	"guard_drain",
	"auto_eff",
	"grow_time",
	"wander_loot",
	"rest_heal",
	"idle_age",
	"seclusion_age",
	"karma_loss",
	"event_insight",
]
const TICKS: Array[String] = ["parry_ticks", "dodge_cd"]


## "owned", "open", or "sealed".
static func status(state: GameState, content: ContentDB, node_id: String) -> String:
	var block: String = DaoTree.can_buy(state, content, node_id)
	if block == "error.dao_owned":
		return "owned"
	return "sealed" if block == "error.dao_prereq" else "open"


static func position(content: ContentDB, node_id: String) -> Vector2:
	var row: Dictionary = content.dao_nodes.get(node_id, {})
	var pos: Array = row.get("pos", [0, 0])
	return Vector2(float(pos[0]), float(pos[1]))


static func needs(content: ContentDB, node_id: String) -> Array[String]:
	var out: Array[String] = []
	var row: Dictionary = content.dao_nodes.get(node_id, {})
	for need: Variant in row.get("prereq", []):
		out.append(str(need))
	return out


## Each entry has a text "key" and either a display "value" or an "arg_key".
static func effects(content: ContentDB, node_id: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var row: Dictionary = content.dao_nodes.get(node_id, {})
	for effect: Dictionary in row.get("effects", []):
		var stat: String = str(effect.get("stat", ""))
		var value: float = absf(float(effect.get("amount", 0.0)))
		var entry: Dictionary = {"key": "dao_fx.%s" % stat}
		if PERCENT.has(stat):
			value = roundf(value * 100.0)
		elif TICKS.has(stat):
			value /= content.combat_float("combat_tick_hz", 10.0)
		elif stat == "seclusion_cap":
			value = content.tuning_float("seclusion_cap_hours_dao", 24.0)
		elif stat == "harmony_path":
			value = roundf((content.tuning_float("harmony_qi_mult", 1.25) - 1.0) * 100.0)
		elif stat == "origin":
			entry["arg_key"] = "origin.%s" % str(effect.get("id", ""))
		entry["value"] = value
		out.append(entry)
	return out
