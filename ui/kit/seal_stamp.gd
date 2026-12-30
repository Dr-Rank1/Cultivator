class_name SealStamp
extends TextureRect

## Carved seal with an icon or one brush glyph.

var _mark: TextureRect
var _char: Label


func _init(content: String = "seal_peak", tone: String = "red", extent: float = 112.0) -> void:
	expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	custom_minimum_size = Vector2(extent, extent)
	size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	size_flags_vertical = Control.SIZE_SHRINK_CENTER
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_mark = Kit.picture(null)
	add_child(Kit.fill(_mark, extent * 0.2))
	_char = Kit.line("", "LabelGlyph")
	_char.remove_meta("base_font")
	_char.add_theme_font_size_override("font_size", int(extent * 0.62))
	add_child(Kit.fill(_char))
	carve(content, tone)


func carve(content: String, tone: String = "red") -> void:
	texture = Kit.tex("seal_" + tone)
	var is_char: bool = content.length() == 1
	_char.visible = is_char
	_mark.visible = not is_char
	var ink: Color = Tokens.c("text-light")
	if is_char:
		_char.text = content
		_char.add_theme_color_override("font_color", ink)
	else:
		_mark.texture = Kit.icon(content)
		_mark.self_modulate = ink


func stamp() -> void:
	Feel.punch(self, 2.2, 0.3)
	Feel.cue("breakthrough_hit")
	Feel.buzz("rare")
