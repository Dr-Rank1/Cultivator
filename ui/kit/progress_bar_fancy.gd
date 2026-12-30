class_name ProgressBarFancy
extends ProgressBar

## Eased bar with a damage trail, shield overlay, shine sweep, and almost-full pulse.

var target: float = 0.0
var shield: float = 0.0
var _trail: float = 0.0
var _hold: float = 0.0
var _time: float = 0.0
var _kind: String = "BarQi"


func _init(kind: String = "BarQi", height: float = 0.0) -> void:
	_kind = kind
	theme_type_variation = kind
	show_percentage = false
	max_value = 1.0
	step = 0.0
	custom_minimum_size = Vector2(64, maxf(height, Tokens.px("bar")))
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	size_flags_vertical = Control.SIZE_SHRINK_CENTER
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func show_ratio(ratio: float, instant: bool = false, guard: float = 0.0) -> void:
	var next: float = clampf(ratio, 0.0, 1.0)
	if not is_equal_approx(guard, shield):
		shield = guard
		queue_redraw()
	if instant or Settings.reduced_motion:
		target = next
		value = next
		_trail = next
		return
	if is_equal_approx(next, target):
		return
	if next < target:
		_trail = maxf(_trail, value)
		_hold = Tokens.t("trail")
	target = next
	set_process(true)


func _process(delta: float) -> void:
	_time += delta
	var rate: float = 1.0 - exp(-delta * 4.0 / Tokens.t("bar"))
	value = target if absf(value - target) < 0.002 else lerpf(value, target, rate)
	if _hold > 0.0:
		_hold -= delta
	else:
		_trail = maxf(value, lerpf(_trail, value, rate * 0.6))
	if _kind == "BarQi" and not Settings.reduced_motion:
		var hot: bool = value >= Tokens.px("almost_full")
		var glow: float = 1.0 + (0.25 * sin(_time * 6.0) if hot else 0.0)
		self_modulate = Color(glow, glow, glow)
		queue_redraw()
	elif _trail - value > 0.002 or value != target:
		queue_redraw()
	else:
		_trail = value
		set_process(false)


func _draw() -> void:
	var w: float = size.x
	if _trail > value + 0.002:
		draw_rect(
			Rect2(w * value, 5, w * (_trail - value), size.y - 10), Tokens.c("text-light", 0.75)
		)
	if shield > 0.0:
		draw_rect(
			Rect2(6, 6, (w - 12) * minf(shield, 1.0), size.y * 0.35), Tokens.c("azure-text", 0.9)
		)
	if _kind == "BarQi" and value > 0.05 and not Settings.reduced_motion:
		var span: float = w * value
		var x: float = fmod(_time / Tokens.t("sweep"), 1.0) * span
		var width: float = minf(120.0, span)
		x = clampf(x - width * 0.5, 0.0, span - width)
		draw_texture_rect(
			Kit.tex("glow"), Rect2(x, 2, width, size.y - 4), false, Color(1, 1, 1, 0.5)
		)
