extends GutTest


func test_extreme_qi_formats_without_raw_float() -> void:
	var text: String = NumberFormat.format(1.0e300)
	assert_true(text.contains("e"), text)
	assert_false(text.contains("100000"), text)


func test_corrupt_saves_do_not_crash() -> void:
	var fs: MemorySaveFs = MemorySaveFs.new()
	var store: SaveStore = SaveStore.new(fs, "user://test_saves_fuzz")
	var rng: SimRng = SimRng.new(16)
	for i: int in 40:
		var junk: String = ""
		for _n: int in 24:
			junk += char(32 + rng.randi_range(0, 90))
		fs.write_text("user://test_saves_fuzz/slot0.json", junk)
		var loaded: Variant = store.load_state()
		assert_true(loaded == null or loaded is GameState)
