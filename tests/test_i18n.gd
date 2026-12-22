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
	]
	var missing: Array[String] = catalog.missing_from(required)
	assert_eq(missing.size(), 0, str(missing))
