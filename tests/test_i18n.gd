extends GutTest


func test_required_keys_exist() -> void:
	var catalog: I18nCatalog = I18nCatalog.new()
	catalog.load_csv()
	assert_eq(catalog.load_error, "")
	var required: Array[String] = [
		"ui.title",
		"ui.version",
		"ui.clock",
		"ui.qi",
		"error.save_recovered",
		"realm.body_tempering",
		"technique.basic_strike",
		"ui.training",
		"ui.guard",
		"intent.lash",
		"item.stones",
		"ui.awakening_rain",
		"dao.thunder",
		"heart.doubt",
		"ui.wander",
		"region.misty_woods",
		"event.mei_herbs.1",
		"speaker.shen_wuya",
		"item.qi_pill",
		"ui.bag",
		"ui.alchemy",
		"artifact.reed_sword",
	]
	var missing: Array[String] = catalog.missing_from(required)
	assert_eq(missing.size(), 0, str(missing))


## Godot's importer drops everything after an unquoted comma.
func test_every_row_has_two_columns() -> void:
	var file: FileAccess = FileAccess.open("res://i18n/strings.csv", FileAccess.READ)
	var catalog: I18nCatalog = I18nCatalog.new()
	catalog.load_csv()
	var broken: Array[String] = []
	while not file.eof_reached():
		var row: PackedStringArray = file.get_csv_line()
		if row.size() == 1 and row[0] == "":
			continue
		if row.size() != 2:
			broken.append(row[0])
		elif row[0] != "keys" and catalog.text(row[0]) != row[1].strip_edges():
			broken.append(row[0])
	assert_eq(broken.size(), 0, str(broken))
