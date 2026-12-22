class_name SimRng
extends RefCounted

## Seedable RNG with serializable state. All sim randomness goes through this.

var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func _init(seed_value: int = 1) -> void:
	_rng.seed = seed_value


func seed_value() -> int:
	return int(_rng.seed)


func get_state() -> int:
	return int(_rng.state)


func set_state(state_value: int) -> void:
	_rng.state = state_value


func randf() -> float:
	return _rng.randf()


func randf_range(from_value: float, to_value: float) -> float:
	return _rng.randf_range(from_value, to_value)


func randi_range(from_value: int, to_value: int) -> int:
	return _rng.randi_range(from_value, to_value)


func weighted_pick(weights: Array[float]) -> int:
	var total: float = 0.0
	for weight: float in weights:
		total += weight
	if total <= 0.0 or weights.is_empty():
		return 0
	var roll: float = _rng.randf() * total
	var cursor: float = 0.0
	for i: int in weights.size():
		cursor += weights[i]
		if roll <= cursor:
			return i
	return weights.size() - 1


func shuffle(items: Array) -> void:
	for i: int in range(items.size() - 1, 0, -1):
		var j: int = _rng.randi_range(0, i)
		var tmp: Variant = items[i]
		items[i] = items[j]
		items[j] = tmp
