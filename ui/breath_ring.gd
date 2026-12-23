extends Control

## Draws the Breath Sync ring from the sim phase. No game rules here.

var phase: float = 0.0


func _ready() -> void:
	custom_minimum_size = Vector2(280, 280)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	accessibility_name = tr("ui.breath")


func set_phase(value: float) -> void:
	phase = value
	queue_redraw()


func _draw() -> void:
	var center: Vector2 = size * 0.5
	var radius: float = minf(size.x, size.y) * 0.42
	draw_arc(center, radius, 0.0, TAU, 64, InkTheme.PAPER_SHADOW, 10.0, true)
	var sweep: float = TAU * clampf(phase, 0.0, 1.0)
	draw_arc(center, radius, -PI * 0.5, -PI * 0.5 + sweep, 64, InkTheme.JADE, 12.0, true)
	draw_circle(center, 18.0, InkTheme.INK)
