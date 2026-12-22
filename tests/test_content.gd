extends GutTest


func test_sample_content_validates() -> void:
	var db: ContentDB = ContentDB.new()
	db.load_from_dir()
	var catalog: I18nCatalog = I18nCatalog.new()
	catalog.load_csv()
	var errors: Array[String] = ContentValidator.new().validate(db, catalog.keys)
	assert_eq(errors.size(), 0, str(errors))
	assert_true(db.has_realm("body_tempering"))
	assert_true(db.techniques.has("basic_strike"))
	assert_eq(db.techniques.size(), 10)
	assert_true(db.enemies.has("mist_sovereign"))


func test_missing_i18n_is_reported() -> void:
	var db: ContentDB = ContentDB.new()
	db.load_from_dir()
	var empty_keys: Dictionary = {}
	var errors: Array[String] = ContentValidator.new().validate(db, empty_keys)
	assert_gt(errors.size(), 0)
