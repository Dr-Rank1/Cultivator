class_name LocaleText
extends RefCounted

## Translated counts and dates for the active locale.

static var _format: LocaleFormat


static func active() -> LocaleFormat:
	if _format == null:
		_format = LocaleFormat.load_locale(TranslationServer.get_locale())
	return _format


static func count(base_key: String, value: float) -> String:
	var shown: String = active().number(value)
	var counted: float = snappedf(value, 0.01)
	var unit: String = TranslationServer.translate(active().plural_key(base_key, counted))
	return "%s %s" % [shown, unit]


## Countdown in whole seconds, rounded up so it never shows 0 early.
static func countdown(seconds: float) -> String:
	return count("unit.second", ceilf(maxf(seconds, 0.0)))


static func date(day_key: String) -> String:
	if not day_key.is_valid_int():
		return ""
	var day_index: int = int(day_key)
	var month: int = int(LocaleFormat.civil_date(day_index)["month"])
	return active().date(day_index, TranslationServer.translate("month.%d" % month))
