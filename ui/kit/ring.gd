class_name Ring
extends Control

## Circular progress ring, optionally filled like a pie.

var ratio: float = 0.0
var color: Color = Tokens.c("gold")
var width: float = 8.0
var pie: bool = false
var track: bool = true


func _init(tint: Color = Color.TRANSPARENT, thickness: float = 8.0) -> void:
	if tint.a > 0.0:
		color = tint
	width = thickness
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	Kit.fill(self)


func show_ratio(value: float) -> void:
	var next: float = clampf(value, 0.0, 1.0)
	if absf(next - ratio) > 0.002 or (next != ratio and (next == 0.0 or next == 1.0)):
		ratio = next
		queue_redraw()


func _draw() -> void:
	var mid: Vector2 = size * 0.5
	var r: float = minf(size.x, size.y) * 0.5 - width * 0.5
	if pie:
		if ratio <= 0.001 or r <= 0.0:
			return
		if ratio >= 0.999:
			draw_circle(mid, r + width * 0.5, color)
			return
		var points: PackedVector2Array = [mid]
		var steps: int = maxi(int(40.0 * ratio), 2)
		for i: int in steps + 1:
			var a: float = -PI * 0.5 + TAU * ratio * float(i) / float(steps)
			points.append(mid + Vector2.from_angle(a) * (r + width * 0.5))
		draw_colored_polygon(points, color)
		return
	if track:
		draw_arc(mid, r, 0, TAU, 64, Tokens.c("ink-night", 0.8), width + 4.0, true)
	if ratio > 0.001:
		draw_arc(mid, r, -PI * 0.5, -PI * 0.5 + TAU * ratio, 64, color, width, true)
