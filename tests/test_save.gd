extends GutTest


func _state() -> GameState:
	var state: GameState = GameState.new()
	state.seed = 7
	state.qi = 12.5
	state.tick = 125
	state.game_seconds = 12.5
	state.last_unix = 1700000000.0
	return state


func test_disk_write_round_trip() -> void:
	var fs: DiskSaveFs = DiskSaveFs.new()
	var path: String = "user://test_disk_save_round.txt"
	assert_true(fs.write_text(path, "qi 12.5"))
	assert_eq(fs.read_text(path), "qi 12.5")
	assert_true(fs.remove_file(path))


func test_round_trip() -> void:
	var fs: MemorySaveFs = MemorySaveFs.new()
	var store: SaveStore = SaveStore.new(fs, "user://test_saves_round")
	assert_true(store.write_state(_state()))
	var loaded: Variant = store.load_state()
	assert_not_null(loaded)
	assert_eq(loaded.qi, 12.5)
	assert_eq(loaded.tick, 125)


func test_failed_rename_keeps_previous_save() -> void:
	var fs: MemorySaveFs = MemorySaveFs.new()
	var store: SaveStore = SaveStore.new(fs, "user://test_saves_fail")
	var first: GameState = _state()
	assert_true(store.write_state(first))
	var second: GameState = _state()
	second.qi = 99.0
	fs.fail_rename_to = store.save_path()
	assert_false(store.write_state(second))
	var loaded: Variant = store.load_state()
	assert_not_null(loaded)
	assert_eq(loaded.qi, 12.5)


func test_corrupt_primary_loads_backup() -> void:
	var fs: MemorySaveFs = MemorySaveFs.new()
	var store: SaveStore = SaveStore.new(fs, "user://test_saves_corrupt")
	assert_true(store.write_state(_state()))
	var newer: GameState = _state()
	newer.qi = 20.0
	assert_true(store.write_state(newer))
	fs.write_text(store.save_path(), "junk text")
	var loaded: Variant = store.load_state()
	assert_not_null(loaded)
	assert_eq(loaded.qi, 12.5)
	assert_eq(store.last_message_key, "error.save_recovered")


func test_corrupt_primary_is_not_rotated_into_backup() -> void:
	var fs: MemorySaveFs = MemorySaveFs.new()
	var store: SaveStore = SaveStore.new(fs, "user://test_saves_corrupt_rotate")
	assert_true(store.write_state(_state()))
	var newer: GameState = _state()
	newer.qi = 20.0
	assert_true(store.write_state(newer))
	fs.write_text(store.save_path(), "junk text")
	var recovered: GameState = _state()
	recovered.qi = 33.0
	assert_true(store.write_state(recovered))
	assert_eq(fs.read_text(store.backup_path(1)).contains("junk text"), false)
	fs.write_text(store.save_path(), "junk again")
	var loaded: Variant = store.load_state()
	assert_not_null(loaded)
	assert_eq(loaded.qi, 12.5)
	assert_eq(store.last_message_key, "error.save_recovered")


func test_fixture_v1_migrates() -> void:
	var codec: SaveCodec = SaveCodec.new()
	var encoded: String = codec.encode(_state())
	var decoded: Variant = codec.decode(encoded)
	assert_not_null(decoded)
	assert_eq(decoded.save_version, 7)
	var fixture: FileAccess = FileAccess.open("res://tests/fixtures/save_v1.json", FileAccess.READ)
	assert_not_null(fixture)
	var fixture_state: Variant = codec.decode(fixture.get_as_text())
	assert_not_null(fixture_state)
	assert_eq(fixture_state.seed, 7)
	var fixture_v2: FileAccess = FileAccess.open(
		"res://tests/fixtures/save_v2.json", FileAccess.READ
	)
	assert_not_null(fixture_v2)
	var v2_state: Variant = codec.decode(fixture_v2.get_as_text())
	assert_not_null(v2_state)
	assert_eq(v2_state.save_version, 7)
	assert_eq(ItemBag.count(v2_state, "qi_pill"), 1.0)
	var fixture_v3: FileAccess = FileAccess.open(
		"res://tests/fixtures/save_v3.json", FileAccess.READ
	)
	assert_not_null(fixture_v3)
	var v3_state: Variant = codec.decode(fixture_v3.get_as_text())
	assert_not_null(v3_state)
	assert_eq(v3_state.save_version, 7)
	assert_eq(v3_state.sect_id, "azure_sword")
	assert_true(v3_state.realm_run.is_empty())
	var fixture_v4: FileAccess = FileAccess.open(
		"res://tests/fixtures/save_v4.json", FileAccess.READ
	)
	assert_not_null(fixture_v4)
	var v4_state: Variant = codec.decode(fixture_v4.get_as_text())
	assert_not_null(v4_state)
	assert_eq(v4_state.save_version, 7)
	assert_eq(int(v4_state.realm_run.get("seed", 0)), 9)
	var fixture_v5: FileAccess = FileAccess.open(
		"res://tests/fixtures/save_v5.json", FileAccess.READ
	)
	assert_not_null(fixture_v5)
	var v5_state: Variant = codec.decode(fixture_v5.get_as_text())
	assert_not_null(v5_state)
	assert_eq(v5_state.save_version, 7)
	assert_eq(v5_state.dao_nodes.size(), 1)
