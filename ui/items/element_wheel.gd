class_name ElementWheel
extends Control

## The five elements in generating order. Covered elements light up and links between them glow.

var have: Array[String] = []
var _time: float = 0.0


func _init(covered: Array[String] = [], side: float = 240.0) -> void:
	have = covered
	custom_minimum_size = Vector2(side, side)
	size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	size_flags_vertical = Control.SIZE_SHRINK_CENTER
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_process(not Feel.calm() and Tokens.budget("layers") > 0)


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _at(i: int) -> Vector2:
	var a: float = -PI * 0.5 + TAU * float(i % 5) / 5.0
	return size * 0.5 + Vector2.from_angle(a) * size.x * 0.36


func _draw() -> void:
	var order: Array[String] = CombatMath.ELEMENTS
	var mid: Vector2 = size * 0.5
	var r: float = size.x * 0.13
	draw_circle(mid, size.x * 0.36, Tokens.c("ink-night", 0.6))
	var core: float = r * 0.9
	draw_texture_rect(
		Kit.icon("seal_yinyang"),
		Rect2(mid - Vector2(core, core), Vector2(core, core) * 2.0),
		false,
		Tokens.c("gold", 0.7)
	)
	for i: int in order.size():
		var a: Vector2 = _at(i)
		var b: Vector2 = _at(i + 1)
		var on: bool = have.has(order[i]) and have.has(order[(i + 1) % 5])
		draw_line(a, b, Tokens.c("gold") if on else Tokens.c("ink-slate"), 8.0 if on else 5.0, true)
		if on:
			draw_circle(a.lerp(b, fposmod(_time * 0.8 + i * 0.2, 1.0)), 7.0, Tokens.c("text-light"))
	for i: int in order.size():
		var at: Vector2 = _at(i)
		var c: Color = Tokens.element(order[i])
		var on: bool = have.has(order[i])
		if on:
			draw_texture_rect(
				Kit.tex("glow"),
				Rect2(at - Vector2(r, r) * 2.0, Vector2(r, r) * 4.0),
				false,
				Color(c, 0.7)
			)
		draw_circle(at, r, Tokens.c("ink-night"))
		draw_circle(at, r * 0.9, c if on else Color(c, 0.12))
		draw_arc(at, r, 0, TAU, 32, c if on else Color(c, 0.4), 3.0, true)
		var g: float = r * 0.6
		draw_texture_rect(
			Kit.icon("el_" + order[i]),
			Rect2(at - Vector2(g, g), Vector2(g, g) * 2.0),
			false,
			Tokens.c("ink-night") if on else Color(c, 0.5)
		)
