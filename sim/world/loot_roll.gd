class_name LootRoll
extends RefCounted

## Weighted loot table rolls. No streak correction.


static func roll(table: Dictionary, rng: SimRng) -> Dictionary:
	var rolls: Variant = table.get("rolls", [])
	if typeof(rolls) != TYPE_ARRAY:
		return {"item": "", "amount": 0.0}
	var rows: Array = rolls
	var weights: Array[float] = []
	for row_raw: Variant in rows:
		if typeof(row_raw) != TYPE_DICTIONARY:
			weights.append(0.0)
			continue
		var row: Dictionary = row_raw
		weights.append(float(row.get("weight", 0.0)))
	if weights.is_empty():
		return {"item": "", "amount": 0.0}
	var index: int = rng.weighted_pick(weights)
	if index < 0 or index >= rows.size() or typeof(rows[index]) != TYPE_DICTIONARY:
		return {"item": "", "amount": 0.0}
	var picked: Dictionary = rows[index]
	var low: int = int(picked.get("min", 1))
	var high: int = int(picked.get("max", low))
	if high < low:
		high = low
	return {"item": str(picked.get("item", "")), "amount": float(rng.randi_range(low, high))}


static func grant(state: GameState, item_id: String, amount: float) -> void:
	if amount == 0.0:
		return
	match item_id:
		"stones":
			state.stones = maxf(state.stones + amount, 0.0)
		"herbs":
			state.herbs = maxf(state.herbs + amount, 0.0)
		"insight":
			state.insight = maxf(state.insight + amount, 0.0)
		"foundation_pill":
			state.foundation_pills = maxi(state.foundation_pills + int(amount), 0)
		"talisman":
			state.talismans = maxi(state.talismans + int(amount), 0)
		_:
			pass
