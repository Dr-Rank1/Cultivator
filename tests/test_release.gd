extends GutTest

const RELEASE: String = "Android Release"
const DEBUG: String = "Android"
const EXCLUDED: Array[String] = [
	"debug/*", "tools/*", "tests/*", "docs/*", ".mcp/*", "addons/gut/*"
]
const SHIPPED: Array[String] = ["res://sim", "res://ui", "res://autoload"]
const BANNED: Array[String] = [
	"res://debug", "res://tools", "res://tests", "debug_jump", "combat_debug", "ui.debug_"
]

var _presets: ConfigFile = ConfigFile.new()


func before_all() -> void:
	assert_eq(_presets.load("res://export_presets.cfg"), OK)


func test_release_preset_is_a_play_bundle() -> void:
	var options: String = _section(RELEASE) + ".options"
	assert_true(_presets.get_value(options, "gradle_build/use_gradle_build"))
	assert_eq(_presets.get_value(options, "gradle_build/export_format"), 1)
	assert_eq(_presets.get_value(options, "gradle_build/target_sdk"), "36")
	assert_true(_presets.get_value(options, "architectures/arm64-v8a"))
	for abi: String in ["armeabi-v7a", "x86", "x86_64"]:
		assert_false(_presets.get_value(options, "architectures/" + abi), abi)
	var package: String = _presets.get_value(options, "package/unique_name")
	assert_false(package.begins_with("com.example"), package)
	assert_true(str(_presets.get_value(_section(RELEASE), "export_path")).ends_with(".aab"))


func test_release_preset_excludes_dev_files() -> void:
	var filters: PackedStringArray = (
		str(_presets.get_value(_section(RELEASE), "exclude_filter")).split(",")
	)
	for pattern: String in EXCLUDED:
		assert_has(filters, pattern)


func test_shown_art_ships_and_unused_art_does_not() -> void:
	var shown: Array[String] = []
	for id: String in ArtCatalog.SPEAKERS:
		shown.append("assets/portraits/%s.webp" % id)
	var sects: Dictionary = Look.data()["sects"]
	for id: String in sects:
		shown.append("assets/portraits/%s.webp" % str((sects[id] as Array)[1]))
	for file: String in DirAccess.get_files_at("res://assets/ui/night"):
		if file.ends_with(".webp"):
			shown.append("assets/ui/night/" + file)
	for preset: String in [RELEASE, DEBUG]:
		var filters: PackedStringArray = (
			str(_presets.get_value(_section(preset), "exclude_filter")).split(",")
		)
		for path: String in shown:
			assert_true(ResourceLoader.exists("res://" + path), path)
			assert_false(_excluded(path, filters), path)
		for file: String in DirAccess.get_files_at("res://assets/portraits"):
			var path: String = "assets/portraits/" + file
			if file.ends_with(".webp") and not shown.has(path):
				assert_true(_excluded(path, filters), path)
		assert_true(_excluded("assets/bg/layers/any.webp", filters))


func _excluded(path: String, filters: PackedStringArray) -> bool:
	for pattern: String in filters:
		if path.matchn(pattern):
			return true
	return false


func test_credits_and_licenses_ship() -> void:
	for preset: String in [RELEASE, DEBUG]:
		var filters: PackedStringArray = (
			str(_presets.get_value(_section(preset), "include_filter")).split(",")
		)
		assert_has(filters, "CREDITS.md")
		assert_has(filters, "assets/fonts/*.txt")
		assert_has(filters, "addons/dialogue_manager/LICENSE")


func test_only_vibrate_permission_and_no_keystore_fields() -> void:
	for preset: String in [RELEASE, DEBUG]:
		var options: String = _section(preset) + ".options"
		var granted: Array[String] = []
		for key: String in _presets.get_section_keys(options):
			assert_false(key.begins_with("keystore/"), key)
			if key.begins_with("permissions/") and _presets.get_value(options, key) is bool:
				if _presets.get_value(options, key):
					granted.append(key)
		assert_eq(granted, ["permissions/vibrate"] as Array[String])
		assert_eq(_presets.get_value(options, "permissions/custom_permissions").size(), 0)


func test_versions_match() -> void:
	var version: String = ProjectSettings.get_setting("application/config/version", "")
	assert_eq(version.split(".").size(), 3)
	assert_eq(Game.version_text, version)
	var code: int = _presets.get_value(_section(RELEASE) + ".options", "version/code")
	assert_gt(code, 1)
	for preset: String in [RELEASE, DEBUG]:
		var options: String = _section(preset) + ".options"
		assert_eq(_presets.get_value(options, "version/name"), version)
		assert_eq(_presets.get_value(options, "version/code"), code)


func test_shipped_code_has_no_debug_hooks() -> void:
	var files: Array[String] = ["res://Main.gd", "res://Main.tscn"]
	for folder: String in SHIPPED:
		_collect(folder, files)
	assert_gt(files.size(), 20)
	for path: String in files:
		if path == "res://ui/debug_hooks.gd":
			continue
		var text: String = FileAccess.get_file_as_string(path)
		for word: String in BANNED:
			assert_false(text.contains(word), "%s mentions %s" % [path, word])
	assert_false(ItemFlow.owns("unlock_alchemy"))
	assert_false(ItemFlow.owns("grant_artifact"))


func test_hooks_stay_off_in_release() -> void:
	assert_false(DebugHooks.available(false))
	assert_false(DebugHooks.available(true, "res://debug/stripped.gd"))
	assert_true(DebugHooks.available(true))


func test_debug_build_still_gets_hooks() -> void:
	var host: VBoxContainer = VBoxContainer.new()
	add_child_autofree(host)
	DebugHooks.attach("cultivate", host, host)
	assert_eq(host.get_child_count(), 4)
	var label: Label = Label.new()
	host.add_child(label)
	DebugHooks.attach("combat", host, label)
	assert_true(host.get_child(5).has_method("on_name_tap"))
	assert_eq(label.gui_input.get_connections().size(), 1)


func _section(preset: String) -> String:
	for section: String in _presets.get_sections():
		if _presets.get_value(section, "name", "") == preset:
			return section
	fail_test("Missing preset " + preset)
	return ""


func _collect(folder: String, files: Array[String]) -> void:
	for file: String in DirAccess.get_files_at(folder):
		if file.ends_with(".gd") or file.ends_with(".tscn"):
			files.append(folder.path_join(file))
	for sub: String in DirAccess.get_directories_at(folder):
		_collect(folder.path_join(sub), files)
