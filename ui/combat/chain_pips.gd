class_name ChainPips
extends Control

## Four resonance pips joined by a flowing line in generating order.

var links: Array[String] = []
var lit: int = 0
var _time: float = 0.0


func _init() -> void:
	custom_minimum_size = Vector2(520, 72)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size_flags_horizontal = Control.SIZE_SHRINK_CENTER


func show_chain(next: Array[String], count: int) -> void:
	if count > lit:
		Feel.punch(self, 1.15)
	links = next
	lit = count
	queue_redraw()


func _process(delta: float) -> void:
	if not Feel.calm():
		_time += delta
		queue_redraw()


func _at(i: int) -> Vector2:
	return Vector2(size.x * (0.5 + (i - (links.size() - 1) * 0.5) * 0.26), size.y * 0.5)


func _draw() -> void:
	for i: int in links.size() - 1:
		var a: Vector2 = _at(i)
		var b: Vector2 = _at(i + 1)
		var on: bool = i + 1 < lit
		draw_line(a, b, Tokens.c("gold") if on else Tokens.c("ink-slate"), 8.0)
		if on or i + 1 == lit:
			var k: float = fposmod(_time * 1.5, 1.0)
			draw_circle(a.lerp(b, k), 8.0, Tokens.c("text-light", 0.9))
	for i: int in links.size():
		var at: Vector2 = _at(i)
		var c: Color = Tokens.element(links[i])
		var on: bool = i < lit
		if on:
			draw_texture_rect(
				Kit.tex("glow"), Rect2(at - Vector2(60, 60), Vector2(120, 120)), false, c
			)
		draw_circle(at, 32.0, Tokens.c("ink-night"))
		draw_circle(at, 28.0, c if on else Color(c, 0.15))
		draw_arc(
			at, 30.0, 0, TAU, 32, c if i <= lit else Color(c, 0.4), 5.0 if i == lit else 3.0, true
		)
		draw_texture_rect(
			Kit.icon("el_" + links[i]),
			Rect2(at - Vector2(18, 18), Vector2(36, 36)),
			false,
			Tokens.c("ink-night") if on else Color(c, 1.0 if i == lit else 0.5)
		)
