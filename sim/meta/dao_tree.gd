class_name DaoTree
extends RefCounted

## Dao Tree purchases, respec, and derived bonuses.


static func can_buy(state: GameState, content: ContentDB, node_id: String) -> String:
	if state.dao_nodes.has(node_id):
		return "error.dao_owned"
	var row: Dictionary = content.dao_nodes.get(node_id, {})
	if row.is_empty():
		return "error.unknown_command"
	var prereq: Variant = row.get("prereq", [])
	if typeof(prereq) == TYPE_ARRAY:
		for need: Variant in prereq:
			if not state.dao_nodes.has(str(need)):
				return "error.dao_prereq"
	if state.dao_insight + 0.0001 < float(row.get("cost", 0)):
		return "error.dao_insight"
	return ""


static func buy(state: GameState, content: ContentDB, node_id: String) -> SimResult:
	var block: String = can_buy(state, content, node_id)
	if block != "":
		return SimResult.fail(block)
	var row: Dictionary = content.dao_nodes.get(node_id, {})
	state.dao_insight -= float(row.get("cost", 0))
	state.dao_nodes.append(node_id)
	apply(state, content)
	return SimResult.success()


static func respec(state: GameState, content: ContentDB) -> SimResult:
	if state.dao_nodes.is_empty():
		return SimResult.fail("error.dao_empty")
	var refund: float = 0.0
	for node_id: String in state.dao_nodes:
		var row: Dictionary = content.dao_nodes.get(node_id, {})
		refund += float(row.get("cost", 0))
	state.dao_insight += refund
	state.dao_nodes.clear()
	apply(state, content)
	return SimResult.success_data({"refund": refund})


static func apply(state: GameState, content: ContentDB) -> void:
	state.dao_qi_bonus = 0.0
	state.dao_hp_bonus = 0.0
	state.dao_atk_bonus = 0.0
	state.dao_seclusion_cap = false
	state.unlocked_origins = []
	var harmony: float = 0.0
	var harmony_path: bool = false
	for node_id: String in state.dao_nodes:
		var row: Dictionary = content.dao_nodes.get(node_id, {})
		var effects: Variant = row.get("effects", [])
		if typeof(effects) != TYPE_ARRAY:
			continue
		for effect_raw: Variant in effects:
			if typeof(effect_raw) != TYPE_DICTIONARY:
				continue
			var effect: Dictionary = effect_raw
			var stat: String = str(effect.get("stat", ""))
			var amount: float = float(effect.get("amount", 0.0))
			if stat == "qi_gain":
				state.dao_qi_bonus += amount
			elif stat == "hp":
				state.dao_hp_bonus += amount
			elif stat == "atk":
				state.dao_atk_bonus += amount
			elif stat == "seclusion_cap":
				state.dao_seclusion_cap = true
			elif stat == "harmony":
				harmony += amount
			elif stat == "harmony_path":
				harmony_path = true
			elif stat == "origin":
				var origin_id: String = str(effect.get("id", ""))
				if origin_id != "" and not state.unlocked_origins.has(origin_id):
					state.unlocked_origins.append(origin_id)
	if state.root_tier == "chaotic":
		state.harmony_mult = 1.0 + harmony
		if harmony_path:
			state.harmony_mult *= content.tuning_float("harmony_qi_mult", 1.25)
	else:
		state.harmony_mult = 1.0


static func bonus(state: GameState, content: ContentDB, stat: String) -> float:
	var total: float = 0.0
	for node_id: String in state.dao_nodes:
		var row: Dictionary = content.dao_nodes.get(node_id, {})
		var effects: Variant = row.get("effects", [])
		if typeof(effects) != TYPE_ARRAY:
			continue
		for effect_raw: Variant in effects:
			if typeof(effect_raw) != TYPE_DICTIONARY:
				continue
			var effect: Dictionary = effect_raw
			if str(effect.get("stat", "")) == stat:
				total += float(effect.get("amount", 0.0))
	return total


static func offline_seconds(state: GameState, content: ContentDB) -> float:
	var hours: float = content.tuning_float("offline_cap_seconds", 28800.0) / 3600.0
	for node_id: String in state.dao_nodes:
		var row: Dictionary = content.dao_nodes.get(node_id, {})
		var effects: Variant = row.get("effects", [])
		if typeof(effects) != TYPE_ARRAY:
			continue
		for effect_raw: Variant in effects:
			if typeof(effect_raw) != TYPE_DICTIONARY:
				continue
			var effect: Dictionary = effect_raw
			if str(effect.get("stat", "")) == "offline_hours":
				hours = maxf(hours, float(effect.get("amount", hours)))
	return hours * 3600.0


static func graph_ok(content: ContentDB) -> bool:
	if content.dao_nodes.size() != 40:
		return false
	for node_id: String in content.dao_nodes.keys():
		var row: Dictionary = content.dao_nodes[node_id]
		var prereq: Variant = row.get("prereq", [])
		if typeof(prereq) != TYPE_ARRAY:
			return false
		for need: Variant in prereq:
			if not content.dao_nodes.has(str(need)):
				return false
			if str(need) == node_id:
				return false
	return true
