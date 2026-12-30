class_name RealmNodes
extends RefCounted

## Resolve non-combat Secret Realm floors.


static func current(state: GameState) -> Dictionary:
	var nodes: Variant = state.realm_run.get("nodes", [])
	var index: int = int(state.realm_run.get("index", 0))
	if typeof(nodes) != TYPE_ARRAY:
		return {}
	var rows: Array = nodes
	if index < 0 or index >= rows.size() or typeof(rows[index]) != TYPE_DICTIONARY:
		return {}
	return rows[index]


static func resolve_safe(
	state: GameState, content: ContentDB, rng: SimRng, kind: String
) -> SimResult:
	var node: Dictionary = current(state)
	if node.is_empty() or str(node.get("kind", "")) != kind:
		return SimResult.fail("error.unknown_command")
	if str(state.realm_run.get("phase", "")) != "map":
		return SimResult.fail("error.unknown_command")
	match kind:
		"rest":
			_heal(state, content, DaoTree.bonus(state, content, "rest_heal"))
		"treasure":
			_marks(state, 6.0)
			_heal(state, content)
		"event":
			return SimResult.fail("error.unknown_command")
		"merchant":
			return SimResult.fail("error.unknown_command")
		_:
			return SimResult.fail("error.unknown_command")
	_finish_floor(state, content, rng)
	return SimResult.success()


static func event_choice(
	state: GameState, content: ContentDB, rng: SimRng, choice: String
) -> SimResult:
	var node: Dictionary = current(state)
	if str(node.get("kind", "")) != "event" or str(state.realm_run.get("phase", "")) != "map":
		return SimResult.fail("error.unknown_command")
	if choice == "insight":
		state.insight += 2.0 * (1.0 + DaoTree.bonus(state, content, "event_insight"))
	elif choice == "risk":
		var ratio: float = float(state.realm_run.get("hp_ratio", 1.0))
		state.realm_run["hp_ratio"] = maxf(ratio - 0.12, 0.15)
		_marks(state, 8.0)
	else:
		return SimResult.fail("error.unknown_command")
	_finish_floor(state, content, rng)
	return SimResult.success()


static func buy(state: GameState, content: ContentDB, rng: SimRng) -> SimResult:
	var node: Dictionary = current(state)
	if str(node.get("kind", "")) != "merchant" or str(state.realm_run.get("phase", "")) != "map":
		return SimResult.fail("error.unknown_command")
	var cost: float = float(content.secret_tuning.get("merchant_cost", 8))
	var marks: float = float(state.realm_run.get("marks", 0.0))
	if marks + 0.0001 < cost:
		return SimResult.fail("error.realm_marks")
	var offers: Array[String] = RelicStack.offer(state, content, rng)
	if offers.is_empty():
		return SimResult.fail("error.unknown_command")
	state.realm_run["marks"] = marks - cost
	var relics: Array = state.realm_run.get("relics", [])
	relics.append(offers[0])
	state.realm_run["relics"] = relics
	_finish_floor(state, content, rng)
	return SimResult.success()


## Walks past a merchant without buying.
static func leave(state: GameState, content: ContentDB, rng: SimRng) -> SimResult:
	var node: Dictionary = current(state)
	if str(node.get("kind", "")) != "merchant" or str(state.realm_run.get("phase", "")) != "map":
		return SimResult.fail("error.unknown_command")
	_finish_floor(state, content, rng)
	return SimResult.success()


static func finish_floor(state: GameState, content: ContentDB, rng: SimRng) -> void:
	_finish_floor(state, content, rng)


static func _finish_floor(state: GameState, content: ContentDB, rng: SimRng) -> void:
	var node: Dictionary = current(state)
	if not node.is_empty():
		node["done"] = true
	_marks(state, float(content.secret_tuning.get("floor_marks", 3)))
	var offers: Array[String] = RelicStack.offer(state, content, rng)
	state.realm_run["offers"] = offers
	state.realm_run["phase"] = "offer" if not offers.is_empty() else "map"
	if offers.is_empty():
		_advance(state)


static func after_pick(state: GameState) -> void:
	_advance(state)


static func _advance(state: GameState) -> void:
	var index: int = int(state.realm_run.get("index", 0)) + 1
	var floors: int = int(state.realm_run.get("floors", 0))
	state.realm_run["index"] = index
	state.realm_run["offers"] = []
	if index >= floors:
		state.realm_run["phase"] = "summary"
		state.realm_run["cleared"] = true
	else:
		state.realm_run["phase"] = "map"


static func _heal(state: GameState, content: ContentDB, extra: float = 0.0) -> void:
	var totals: Dictionary = RelicStack.totals(state, content)
	var heal: float = float(content.secret_tuning.get("rest_heal_frac", 0.28))
	heal += float(totals.get("heal", 0.0))
	heal += extra
	var ratio: float = float(state.realm_run.get("hp_ratio", 1.0))
	state.realm_run["hp_ratio"] = minf(ratio + heal, 1.0)


static func _marks(state: GameState, amount: float) -> void:
	var marks: float = float(state.realm_run.get("marks", 0.0)) + amount
	state.realm_run["marks"] = maxf(marks, 0.0)


static func can_buy(state: GameState, content: ContentDB) -> bool:
	var cost: float = float(content.secret_tuning.get("merchant_cost", 8))
	return float(state.realm_run.get("marks", 0.0)) + 0.0001 >= cost
