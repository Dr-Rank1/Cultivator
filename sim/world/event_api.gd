class_name EventAPI
extends RefCounted

## Whitelisted event mutations. Dialogue may call only these methods.

const METHODS: Array[String] = [
	"give_item",
	"add_karma",
	"add_dao_heart",
	"set_flag",
	"clear_flag",
	"has_flag",
	"start_fight",
	"teach_technique",
	"add_years",
	"add_insight",
	"karma",
	"dao_heart",
	"realm_order",
]

var state: GameState
var content: ContentDB
var pending_fight: String = ""
var last_item: String = ""
var last_amount: float = 0.0


func _init(game_state: GameState, db: ContentDB) -> void:
	state = game_state
	content = db


func give_item(item_id: String, amount: float) -> void:
	LootRoll.grant(state, item_id, amount)
	last_item = item_id
	last_amount = amount


func add_karma(delta: float) -> void:
	var low: float = content.world_float("karma_min", -100.0)
	var high: float = content.world_float("karma_max", 100.0)
	if delta < 0.0:
		delta *= 1.0 + DaoTree.bonus(state, content, "karma_loss")
	state.karma = clampf(state.karma + delta, low, high)


func add_dao_heart(delta: float) -> void:
	state.dao_heart = clampf(state.dao_heart + delta, 0.0, 100.0)


func set_flag(flag: String) -> void:
	if flag.is_empty():
		return
	state.flags[flag] = true


func clear_flag(flag: String) -> void:
	state.flags.erase(flag)


func has_flag(flag: String) -> bool:
	return bool(state.flags.get(flag, false))


func start_fight(enemy_id: String) -> void:
	if content.enemies.has(enemy_id):
		pending_fight = enemy_id
		state.pending_fight = enemy_id


func teach_technique(technique_id: String) -> void:
	if not content.techniques.has(technique_id):
		return
	if state.known_techniques.has(technique_id):
		return
	state.known_techniques.append(technique_id)


func add_years(years: float) -> void:
	state.lifespan_years += years


func add_insight(amount: float) -> void:
	if amount > 0.0:
		amount *= 1.0 + DaoTree.bonus(state, content, "event_insight")
	state.insight += amount


func karma() -> float:
	return state.karma


func dao_heart() -> float:
	return state.dao_heart


func realm_order() -> int:
	return content.realm_order(state.realm_id)
