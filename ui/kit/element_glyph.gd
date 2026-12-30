class_name ElementGlyph
extends Control

## Shape plus color for each element, on a dark disc so it reads on any ground.

var element: String = ""
var _mark: TextureRect


func _init(element_name: String = "wood", extent: float = 56.0) -> void:
	custom_minimum_size = Vector2(extent, extent)
	size_flags_vertical = Control.SIZE_SHRINK_CENTER
	size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_mark = Kit.picture(null)
	add_child(Kit.fill(_mark, extent * 0.18))
	show_element(element_name)


func show_element(element_name: String) -> void:
	element = element_name
	var known: bool = Tokens.table("elements").has(element)
	_mark.texture = Kit.icon("el_" + element if known else "attack")
	_mark.self_modulate = Tokens.element(element)
	accessibility_name = tr("element." + element) if known else ""
	queue_redraw()


func _draw() -> void:
	var r: float = minf(size.x, size.y) * 0.5
	draw_circle(size * 0.5, r, Tokens.c("ink-night"))
	draw_arc(size * 0.5, r - 1.5, 0, TAU, 32, Tokens.element(element, 0.7), 3.0, true)
