class_name Tokens
extends RefCounted

## Design tokens from data/tuning/ui.json, which mirrors docs/DESIGN.md.

const PATH: String = "res://data/tuning/ui.json"

static var _data: Dictionary = {}
static var _colors: Dictionary = {}


static func data() -> Dictionary:
	if _data.is_empty():
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(PATH))
		_data = parsed if parsed is Dictionary else {}
	return _data


static func table(key: String) -> Dictionary:
	return data().get(key, {})


static func c(token: String, alpha: float = 1.0) -> Color:
	if not _colors.has(token):
		_colors[token] = Color.html(str(table("colors").get(token, "#FFFFFF")))
	var color: Color = _colors[token]
	color.a = alpha
	return color


static func font(role: String) -> int:
	return int(table("type").get(role, 32))


static func px(key: String) -> float:
	return float(table("size").get(key, 0.0))


static func t(key: String) -> float:
	return float(table("motion").get(key, 0.0))


static func tiers() -> Array:
	return data().get("rarity", [])


static func tier_rank(tier: String) -> int:
	return maxi(tiers().find(tier), 0)


static func tier_color(tier: String, alpha: float = 1.0) -> Color:
	var color: Color = Color.html(str(table("rarity_colors").get(tier, "#A89F8D")))
	color.a = alpha
	return color


static func tier_value(key: String, tier: String) -> float:
	return float(table(key).get(tier, 0.0))


static func element(name: String, alpha: float = 1.0) -> Color:
	if not table("elements").has(name):
		return c("text-light", alpha)
	var color: Color = Color.html(str(table("elements")[name]))
	color.a = alpha
	return color


static func budget(key: String) -> int:
	var row: Dictionary = table("quality").get(Settings.quality, {})
	return int(row.get(key, 0))
