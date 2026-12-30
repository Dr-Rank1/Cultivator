class_name LocaleFormat
extends RefCounted

## Plural rules, number style, and date order for one locale. Rules live in data/locales.json.

const PATH: String = "res://data/locales.json"

var plural_rule: String = "one_other"
var decimal_separator: String = "."
var chinese_units: bool = false
var date_format: String = "{year}-{month}-{day}"


static func load_locale(locale: String, path: String = PATH) -> LocaleFormat:
	var out: LocaleFormat = LocaleFormat.new()
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if typeof(parsed) != TYPE_DICTIONARY:
		return out
	var locales: Dictionary = (parsed as Dictionary).get("locales", {})
	var fallback: String = str((parsed as Dictionary).get("default", "en"))
	var row: Dictionary = locales.get(locale, locales.get(fallback, {}))
	out.plural_rule = str(row.get("plural_rule", out.plural_rule))
	out.decimal_separator = str(row.get("decimal_separator", out.decimal_separator))
	out.chinese_units = bool(row.get("chinese_units", out.chinese_units))
	out.date_format = str(row.get("date_format", out.date_format))
	return out


## Returns the plural category for a count: "one" or "other".
func plural_category(count: float) -> String:
	if plural_rule == "one_other" and is_equal_approx(count, 1.0):
		return "one"
	return "other"


func plural_key(base_key: String, count: float) -> String:
	return "%s.%s" % [base_key, plural_category(count)]


func number(value: float) -> String:
	return NumberFormat.format(value, chinese_units).replace(".", decimal_separator)


## Civil date for a day count since 1970-01-01. Pure arithmetic, so no engine clock is needed.
static func civil_date(day_index: int) -> Dictionary:
	var shifted: int = day_index + 719468
	var era: int = int(floor(float(shifted) / 146097.0))
	var day_of_era: int = shifted - era * 146097
	var year_of_era: int = int(
		floor(
			(
				float(
					(
						day_of_era
						- int(floor(day_of_era / 1460.0))
						+ int(floor(day_of_era / 36524.0))
						- int(floor(day_of_era / 146096.0))
					)
				)
				/ 365.0
			)
		)
	)
	var day_of_year: int = (
		day_of_era
		- (365 * year_of_era + int(floor(year_of_era / 4.0)) - int(floor(year_of_era / 100.0)))
	)
	var month_slot: int = int(floor((5 * day_of_year + 2) / 153.0))
	var day: int = day_of_year - int(floor((153 * month_slot + 2) / 5.0)) + 1
	var month: int = month_slot + 3 if month_slot < 10 else month_slot - 9
	var year: int = year_of_era + era * 400 + (1 if month <= 2 else 0)
	return {"year": year, "month": month, "day": day}


func date(day_index: int, month_name: String) -> String:
	var parts: Dictionary = civil_date(day_index)
	return date_format.format(
		{"year": str(parts["year"]), "month": month_name, "day": str(parts["day"])}
	)
