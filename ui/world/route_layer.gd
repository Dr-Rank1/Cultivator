class_name RouteLayer
extends Control

## A winding dashed route that draws itself, with fog over the unexplored part.

var points: PackedVector2Array = []
var lit: float = 1.0
var drawn: float = 0.0
var fog: bool = true
var _time: float = 0.0


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	Kit.fill(self)


func reveal(share: float) -> void:
	lit = share
	if Feel.calm():
		drawn = 1.0
		queue_redraw()
		return
	Ui.tween(self).set_trans(Tween.TRANS_SINE).tween_property(
		self, "drawn", 1.0, Look.tune("route_draw")
	)


func _process(delta: float) -> void:
	if not Feel.calm():
		_time += delta
		queue_redraw()


func _draw() -> void:
	if points.size() < 2:
		return
	var curve: PackedVector2Array = []
	for i: int in points.size() - 1:
		var a: Vector2 = points[i] * size
		var b: Vector2 = points[i + 1] * size
		var bend: Vector2 = (a + b) * 0.5 + (b - a).orthogonal() * (0.18 if i % 2 == 0 else -0.18)
		for k: int in 16:
			curve.append(a.lerp(bend, k / 16.0).lerp(bend.lerp(b, k / 16.0), k / 16.0))
	var shown: int = int(curve.size() * drawn)
	var bright: int = int(curve.size() * lit)
	for i: int in range(0, shown - 1, 2):
		var on: bool = i < bright
		var color: Color = Tokens.c("gold", 0.9) if on else Tokens.c("text-muted", 0.35)
		if on:
			var wave: float = fposmod(_time * 10.0 - i, 32.0) / 32.0
			color.a = 0.55 + 0.45 * wave
		draw_line(curve[i], curve[i + 1], Tokens.c("ink-night", 0.6), 12.0, true)
		draw_line(curve[i], curve[i + 1], color, 6.0, true)
	if fog and lit < 1.0:
		var mist: Texture2D = Kit.tex("mist")
		for i: int in points.size():
			if float(i) / points.size() >= lit:
				var drift: float = sin(_time * 0.3 + i) * 30.0
				var extent: Vector2 = Vector2(560, 300)
				draw_texture_rect(
					mist,
					Rect2(points[i] * size - extent * 0.5 + Vector2(drift, 0), extent),
					false,
					Tokens.c("text-muted", (0.5 if lit <= 0.0 else 0.22) * drawn)
				)
