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
