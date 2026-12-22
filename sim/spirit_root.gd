class_name SpiritRoot
extends RefCounted

## Two-step spirit-root roll: tier first, then weights that match the tier.

const ELEMENTS: Array[String] = ["wood", "fire", "earth", "metal", "water"]
const TIERS: Array[String] = ["heavenly", "true", "mixed", "chaotic"]

var tier: String = "mixed"
var weights: Array[int] = [0, 0, 0, 0, 0]
var primary: String = "wood"


static func roll(rng: SimRng, content: ContentDB) -> SpiritRoot:
	var root: SpiritRoot = SpiritRoot.new()
	var tier_weights: Array[float] = [
		content.tuning_float("root_tier_weight_heavenly", 4.0),
		content.tuning_float("root_tier_weight_true", 18.0),
		content.tuning_float("root_tier_weight_mixed", 38.0),
		content.tuning_float("root_tier_weight_chaotic", 40.0),
	]
	root.tier = TIERS[rng.weighted_pick(tier_weights)]
	root.weights = _weights_for_tier(rng, content, root.tier)
	root.primary = _primary_of(root.weights, content)
	return root


static func _weights_for_tier(rng: SimRng, content: ContentDB, tier: String) -> Array[int]:
	var present_count: int = 3
	var present_min: int = int(content.tuning_float("root_present_threshold", 20.0))
	var heavenly_min: int = int(content.tuning_float("root_heavenly_min", 90.0))
	match tier:
		"heavenly":
			present_count = 1
			present_min = heavenly_min
		"true":
			present_count = 2
		"chaotic":
			present_count = 4 + rng.randi_range(0, 1)
		_:
			present_count = 3
	var order: Array[int] = [0, 1, 2, 3, 4]
	rng.shuffle(order)
	var present: Dictionary = {}
	for i: int in present_count:
		present[order[i]] = true
	var weights: Array[int] = [0, 0, 0, 0, 0]
	var absent_max: int = present_min - 1
	if tier == "heavenly":
		absent_max = int(content.tuning_float("root_present_threshold", 20.0)) - 1
	for i: int in 5:
		if present.has(i):
			weights[i] = rng.randi_range(present_min, 100)
		else:
			weights[i] = rng.randi_range(0, maxi(absent_max, 0))
	return weights


static func _primary_of(weights: Array[int], content: ContentDB) -> String:
	var threshold: int = int(content.tuning_float("root_present_threshold", 20.0))
	var best_index: int = 0
	var best_weight: int = -1
	for i: int in ELEMENTS.size():
		if weights[i] < threshold:
			continue
		if weights[i] > best_weight:
			best_weight = weights[i]
			best_index = i
	return ELEMENTS[best_index]


func to_weights() -> Array[int]:
	return weights.duplicate()
