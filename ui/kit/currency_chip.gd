class_name CurrencyChip
extends PanelContainer

## Icon and value that counts up when it changes.

var value: float = 0.0
var text_node: Label
var _seen: bool = false


func _init(
	glyph_name: String = "stones", tone: String = "", color: Color = Color.TRANSPARENT
) -> void:
	theme_type_variation = "Chip" + tone
	custom_minimum_size.y = Tokens.px("chip")
	size_flags_vertical = Control.SIZE_SHRINK_CENTER
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var tint: Color = color if color.a > 0.0 else Tokens.c("jade")
	text_node = Kit.line("0")
	add_child(Kit.row([Kit.glyph(glyph_name, 32, tint), text_node], 8, true))


func show_value(next: float, animate: bool = true) -> void:
	if _seen and is_equal_approx(next, value):
		return
	var before: float = value
	value = next
	if animate and _seen and is_visible_in_tree():
		Feel.count_up(text_node, before, next)
		if next > before:
			Feel.punch(self)
	else:
		text_node.text = Kit.num(next)
	_seen = true
