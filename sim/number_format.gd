class_name NumberFormat
extends RefCounted

## Compact display for 64-bit floats from 0 to 1e308.

const SUFFIXES: Array[String] = ["", "K", "M", "B", "T"]
const CN_UNITS: Array[String] = ["", "万", "亿", "兆", "京"]


static func format(value: float, chinese_units: bool = false) -> String:
	if is_nan(value):
		return "NaN"
	if is_inf(value):
		return "Inf" if value > 0.0 else "-Inf"
	var sign_text: String = "-" if value < 0.0 else ""
	var abs_value: float = absf(value)
	if abs_value < 1000.0:
		return sign_text + _trim(abs_value)
	if chinese_units:
		return sign_text + _format_grouped(abs_value, 10000.0, CN_UNITS)
	if abs_value >= 1.0e33:
		return sign_text + _scientific(abs_value)
	return sign_text + _format_grouped(abs_value, 1000.0, SUFFIXES)


static func _format_grouped(abs_value: float, base: float, units: Array[String]) -> String:
	var scaled: float = abs_value
	var unit_index: int = 0
	while scaled >= base and unit_index < units.size() - 1:
		scaled /= base
		unit_index += 1
	if unit_index == units.size() - 1 and scaled >= base:
		return _scientific(abs_value)
	return _trim(scaled) + units[unit_index]


static func _scientific(abs_value: float) -> String:
	var exponent: int = int(floor(log(abs_value) / log(10.0)))
	var mantissa: float = abs_value / pow(10.0, float(exponent))
	return "%s e%d" % [_trim(mantissa), exponent]


static func _trim(value: float) -> String:
	if is_equal_approx(value, roundf(value)):
		return str(int(roundf(value)))
	var text: String = "%.2f" % value
	while text.ends_with("0"):
		text = text.substr(0, text.length() - 1)
	if text.ends_with("."):
		text = text.substr(0, text.length() - 1)
	return text
