extends GutTest


func test_same_seed_same_sequence() -> void:
	var a: SimRng = SimRng.new(42)
	var b: SimRng = SimRng.new(42)
	assert_eq(a.randi_range(1, 1000), b.randi_range(1, 1000))
	assert_eq(a.randf(), b.randf())


func test_state_round_trip() -> void:
	var rng: SimRng = SimRng.new(7)
	rng.randf()
	var state_value: int = rng.get_state()
	var next_value: float = rng.randf()
	rng.set_state(state_value)
	assert_eq(rng.randf(), next_value)


func test_weighted_pick_and_shuffle() -> void:
	var rng: SimRng = SimRng.new(3)
	var weights: Array[float] = [0.0, 1.0, 0.0]
	assert_eq(rng.weighted_pick(weights), 1)
	var items: Array = [1, 2, 3, 4]
	rng.shuffle(items)
	assert_eq(items.size(), 4)
