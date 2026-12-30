extends RefCounted

## Checks a live control tree against docs/DESIGN.md.

const NEEDS_VARIATION: Array[String] = ["Button", "Label", "Panel", "PanelContainer"]


static func check(root: Node) -> Array[String]:
	var found: Array[String] = []
	var palette: Array[String] = []
	for table: String in ["colors", "rarity_colors", "elements"]:
		for hex: String in Tokens.table(table).values():
			palette.append(Color.html(hex).to_html(false))
	_walk(root, palette, found)
	return found


static func _walk(node: Node, palette: Array[String], found: Array[String]) -> void:
	if node is Control and (node as Control).visible:
		_one(node, palette, found)
	for child: Node in node.get_children():
		_walk(child, palette, found)


static func _one(node: Control, palette: Array[String], found: Array[String]) -> void:
	var where: String = "%s '%s'" % [node.get_class(), node.get("text")]
	var variation: StringName = node.theme_type_variation
	if (
		node.get_class() in NEEDS_VARIATION
		and Kit.theme().get_type_variation_base(variation) == &""
	):
		found.append(where + " has no kit variation")
	if node is BaseButton and not node is FeelButton:
		found.append(where + " is pressable outside the kit")
	if node is BaseButton or node is Range and not node is ProgressBar or node is LineEdit:
		var least: float = Tokens.px("touch")
		var extent: Vector2 = node.get_combined_minimum_size()
		if extent.x < least or extent.y < least:
			found.append("%s is only %s" % [where, extent])
	if (
		(node is Label or node is Button)
		and node.get_theme_font_size("font_size") < Tokens.font("caption")
	):
		found.append(where + " text is too small")
	for key: String in ["normal", "panel", "fill", "background", "pressed"]:
		if node.has_theme_stylebox_override(key):
			_box(node.get_theme_stylebox(key), where, palette, found)


static func _box(
	box: StyleBox, where: String, palette: Array[String], found: Array[String]
) -> void:
	if box is StyleBoxFlat:
		var flat: StyleBoxFlat = box
		for color: Color in [flat.bg_color, flat.border_color]:
			if color.a > 0.0 and not palette.has(color.to_html(false)):
				found.append("%s uses off-palette %s" % [where, color.to_html(false)])
