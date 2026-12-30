extends GutTest


func test_english_plurals() -> void:
	var locale: LocaleFormat = LocaleFormat.load_locale("en")
	assert_eq(locale.plural_key("unit.second", 1.0), "unit.second.one")
	assert_eq(locale.plural_key("unit.second", 0.0), "unit.second.other")
	assert_eq(locale.plural_key("unit.second", 1.5), "unit.second.other")
	assert_eq(locale.plural_key("unit.second", 450.0), "unit.second.other")


func test_other_rules_change_output() -> void:
	var locale: LocaleFormat = LocaleFormat.new()
	locale.plural_rule = "other"
	locale.decimal_separator = ","
	locale.date_format = "{year}/{month}/{day}"
	assert_eq(locale.plural_category(1.0), "other")
	assert_eq(locale.number(1500.0), "1,5K")
	assert_eq(locale.date(0, "01"), "1970/01/1")


func test_unknown_locale_falls_back_to_default() -> void:
	var locale: LocaleFormat = LocaleFormat.load_locale("xx")
	assert_eq(locale.date(0, "Jan"), "1 Jan 1970")


func test_civil_dates() -> void:
	assert_eq(LocaleFormat.civil_date(0), {"year": 1970, "month": 1, "day": 1})
	assert_eq(LocaleFormat.civil_date(-1), {"year": 1969, "month": 12, "day": 31})
	assert_eq(LocaleFormat.civil_date(11016), {"year": 2000, "month": 2, "day": 29})
	assert_eq(LocaleFormat.civil_date(20817), {"year": 2026, "month": 12, "day": 30})
	for day: int in range(19000, 23000, 37):
		var expected: Dictionary = Time.get_date_dict_from_unix_time(day * 86400)
		var got: Dictionary = LocaleFormat.civil_date(day)
		assert_eq(got["year"], expected["year"])
		assert_eq(got["month"], expected["month"])
		assert_eq(got["day"], expected["day"])


func test_locale_strings_exist() -> void:
	var catalog: I18nCatalog = I18nCatalog.new()
	catalog.load_csv()
	var required: Array[String] = ["unit.second.one", "unit.second.other"]
	for month: int in range(1, 13):
		required.append("month.%d" % month)
	var missing: Array[String] = catalog.missing_from(required)
	assert_eq(missing.size(), 0, str(missing))
