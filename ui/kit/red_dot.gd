class_name RedDot
extends Control

## Claimable marker. Only sim-derived counts may drive it.

var count: int = 0
var _dot: TextureRect
var _pill: PanelContainer
var _text: Label


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	Kit.pin(self, Vector2(1, 0), Vector2(48, 48), Vector2(-14, 14))
	_dot = Kit.picture(Kit.tex("dot"))
	add_child(Kit.pin(_dot, Vector2(0.5, 0.5), Vector2(28, 28)))
	_text = Kit.line("", "LabelChip")
	_pill = Kit.panel("Badge", _text)
	_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(Kit.pin(_pill, Vector2(0.5, 0.5), Vector2(48, 40)))
	_pill.grow_horizontal = Control.GROW_DIRECTION_BOTH
	visible = false


func show_count(value: int) -> void:
	count = maxi(value, 0)
	visible = count > 0
	_dot.visible = count == 1
	_pill.visible = count > 1
	var cap: int = int(Tokens.px("badge_cap"))
	_text.text = "%d+" % cap if count > cap else str(count)
