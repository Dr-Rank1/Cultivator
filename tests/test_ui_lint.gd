extends GutTest

const UiLint: GDScript = preload("res://tests/ui_lint.gd")
const REQUIRED: Array[String] = [
	"ButtonPrimary",
	"ButtonSecondary",
	"ButtonIcon",
	"ButtonDanger",
	"PanelLacquer",
	"PanelScroll",
	"Chip",
	"Badge",
	"BarQi",
	"BarHP",
	"TabButton",
	"Slot_Mortal",
	"Slot_Spirit",
	"Slot_Earth",
	"Slot_Heaven",
	"Slot_Immortal",
	"ToastCard",
	"SheetPanel",
	"RowCard",
]
const SCANNED: Array[String] = [
	"res://ui/kit",
	"res://ui/gallery",
	"res://ui/shell",
	"res://ui/home",
	"res://ui/items",
	"res://ui/world",
	"res://ui/meta",
	"res://ui/combat",
	"res://ui/ceremony",
]


func test_project_theme_has_every_variation() -> void:
	assert_eq(ProjectSettings.get_setting("gui/theme/custom"), "res://ui/theme/ninefold.tres")
	for type: String in REQUIRED:
		assert_ne(Kit.theme().get_type_variation_base(type), &"", type)


func test_tokens_match_the_design_spec() -> void:
	var spec: String = FileAccess.get_file_as_string("res://docs/DESIGN.md").to_upper()
	for table: String in ["colors", "rarity_colors", "elements"]:
		for hex: String in Tokens.table(table).values():
			assert_string_contains(spec, hex.to_upper())


func test_theme_colors_are_in_palette() -> void:
	var palette: Array[String] = []
	for hex: String in Tokens.table("colors").values():
		palette.append(Color.html(hex).to_html(false))
	var theme: Theme = Kit.theme()
	for type: String in theme.get_stylebox_type_list():
		for key: String in theme.get_stylebox_list(type):
			var box: StyleBoxFlat = theme.get_stylebox(key, type) as StyleBoxFlat
			if box != null:
				assert_has(palette, box.bg_color.to_html(false), type)


func test_scenes_carry_variations() -> void:
	var raw: RegEx = RegEx.create_from_string('type="(Button|Label|Panel|PanelContainer)"')
	var scenes: Array[String] = _files("res://ui", ".tscn")
	assert_gt(scenes.size(), 0)
	for path: String in scenes:
		for block: String in FileAccess.get_file_as_string(path).split("[node "):
			if raw.search(block.get_slice("]", 0)) != null:
				assert_string_contains(block, "theme_type_variation", path)


func test_only_the_kit_makes_raw_controls() -> void:
	var raw: RegEx = RegEx.create_from_string(
		(
			"\\b(Button|Label|Panel|PanelContainer|ProgressBar|LineEdit)\\.new\\("
			+ "|\\b(CheckBox|CheckButton|HSlider|TextureButton)\\.new\\("
		)
	)
	var literal: RegEx = RegEx.create_from_string(
		"Color\\(0?\\.[0-9]|Color\\.html|StyleBoxFlat\\.new"
	)
	for folder: String in SCANNED:
		for path: String in _files(folder, ".gd"):
			if path.begins_with("res://ui/kit"):
				continue
			var text: String = FileAccess.get_file_as_string(path)
			assert_null(raw.search(text), path + " makes a raw control")
			assert_null(literal.search(text), path + " hard-codes a color or style")


func test_every_literal_key_is_translated() -> void:
	var key: RegEx = RegEx.create_from_string('"(ui\\.[a-z0-9_]*[a-z0-9])"')
	var used: Array[String] = []
	for folder: String in SCANNED:
		for path: String in _files(folder, ".gd"):
			for hit: RegExMatch in key.search_all(FileAccess.get_file_as_string(path)):
				if not used.has(hit.get_string(1)):
					used.append(hit.get_string(1))
	assert_gt(used.size(), 200)
	var missing: Array[String] = Game.catalog.missing_from(used)
	assert_eq(missing.size(), 0, str(missing))


func test_gallery_tree_passes_lint() -> void:
	var gallery: Control = (load("res://ui/gallery/UIGallery.tscn") as PackedScene).instantiate()
	add_child_autofree(gallery)
	gallery.call("_open_sheet")
	var found: Array[String] = UiLint.check(gallery)
	assert_eq(found.size(), 0, "\n".join(found))


func test_lint_catches_violations() -> void:
	var host: Control = Control.new()
	add_child_autofree(host)
	var bad: Button = Button.new()
	bad.add_theme_font_size_override("font_size", 12)
	var box: StyleBoxFlat = StyleBoxFlat.new()
	box.bg_color = Color.MAGENTA
	bad.add_theme_stylebox_override("normal", box)
	host.add_child(bad)
	assert_eq((UiLint.check(host) as Array).size(), 6)


func _files(folder: String, ext: String) -> Array[String]:
	var out: Array[String] = []
	for file: String in DirAccess.get_files_at(folder):
		if file.ends_with(ext):
			out.append(folder.path_join(file))
	for sub: String in DirAccess.get_directories_at(folder):
		out.append_array(_files(folder.path_join(sub), ext))
	return out
