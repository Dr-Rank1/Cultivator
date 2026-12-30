class_name BrushFrame
extends RefCounted

## Tinted 9-slice dry-brush frames for buttons, tabs, and bars.

static var _cache: Dictionary[String, StyleBoxTexture] = {}


static func button(fill: Color) -> StyleBoxTexture:
	return _box("button_frame", fill, Vector2(32, 20), Vector2(16, 12))


static func bar(fill: Color) -> StyleBoxTexture:
	return _box("bar_frame", fill, Vector2(16, 6), Vector2.ZERO)


static func track(fill: Color) -> StyleBoxTexture:
	return _box("bar_track", fill, Vector2(12, 6), Vector2.ZERO)


## The active tab is a cinnabar stroke. The others are pale ink.
static func style_tab(tab: Button, active: bool) -> void:
	if tab.has_meta("active") and bool(tab.get_meta("active")) == active:
		return
	tab.set_meta("active", active)
	var fill: Color = InkTheme.CINNABAR if active else InkTheme.PAPER_SHADOW
	var text: Color = InkTheme.PAPER if active else InkTheme.INK
	var idle: StyleBoxTexture = _box("tab_frame", fill, Vector2(32, 20), Vector2(16, 12))
	var down: StyleBoxTexture = _box(
		"tab_frame", InkTheme.CINNABAR, Vector2(32, 20), Vector2(16, 12)
	)
	for state: String in ["normal", "hover", "focus"]:
		tab.add_theme_stylebox_override(state, idle)
	tab.add_theme_stylebox_override("pressed", down)
	for state: String in ["font_color", "font_hover_color", "font_focus_color"]:
		tab.add_theme_color_override(state, text)
	tab.add_theme_color_override("font_pressed_color", InkTheme.PAPER)
	tab.add_theme_color_override("font_hover_pressed_color", InkTheme.PAPER)


static func _box(frame: String, fill: Color, cut: Vector2, pad: Vector2) -> StyleBoxTexture:
	var key: String = frame + fill.to_html()
	if _cache.has(key):
		return _cache[key]
	var box: StyleBoxTexture = StyleBoxTexture.new()
	box.texture = load("res://assets/ui/%s.png" % frame) as Texture2D
	box.modulate_color = fill
	box.texture_margin_left = cut.x
	box.texture_margin_right = cut.x
	box.texture_margin_top = cut.y
	box.texture_margin_bottom = cut.y
	box.content_margin_left = pad.x
	box.content_margin_right = pad.x
	box.content_margin_top = pad.y
	box.content_margin_bottom = pad.y
	_cache[key] = box
	return box
