class_name QiGauge
extends Control

## Round dantian gauge with a liquid fill.

var level: float = 0.0
var _target: float = 0.0
var _bubbles: float = 0.0
var _full: bool = false
var _mat: ShaderMaterial
var _halo: TextureRect
var _ring: Ring
var _value: Label
var _cost: Label


func _init() -> void:
	custom_minimum_size = Vector2(340, 340)
	size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_halo = Kit.glow(Tokens.c("jade", 0.5))
	add_child(Kit.fill(_halo, -110))
	add_child(Kit.fill(Kit.picture(Kit.tex("gauge"))))
	var liquid: ColorRect = Ui.veil(Color.WHITE)
	Kit.fill(liquid, 62)
	_mat = ShaderMaterial.new()
	_mat.shader = load("res://ui/fx/liquid.gdshader")
	_mat.set_shader_parameter("deep", Tokens.c("jade-ink").lerp(Tokens.c("ink-night"), 0.4))
	_mat.set_shader_parameter("bright", Tokens.c("jade-deep"))
	_mat.set_shader_parameter("motion", 0.0 if Settings.reduced_motion else 1.0)
	liquid.material = _mat
	add_child(liquid)
	_ring = Ring.new(Tokens.c("jade"), 10.0)
	Kit.fill(_ring, 44)
	add_child(_ring)
	_value = Kit.line("", "LabelHeading")
	_value.add_theme_color_override("font_outline_color", Tokens.c("ink-night"))
	_value.add_theme_constant_override("outline_size", 14)
	_cost = Kit.line("", "LabelScene")
	_cost.add_theme_constant_override("outline_size", 14)
	var shade: TextureRect = Kit.picture(Kit.tex("glow"))
	shade.stretch_mode = TextureRect.STRETCH_SCALE
	shade.self_modulate = Tokens.c("ink-night", 0.9)
	add_child(Kit.pin(shade, Vector2(0.5, 0.5), Vector2(280, 200)))
	var box: VBoxContainer = Kit.col([_value, _cost], 0)
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(Kit.fill(box))


func show_qi(qi: float, cost: float, ratio: float, instant: bool = false) -> void:
	_target = ratio
	if instant or Settings.reduced_motion:
		level = ratio
		_apply()
	Ui.set_text(_value, Kit.num(floorf(qi)))
	Ui.set_text(_cost, "/ %s" % Kit.num(cost))
	accessibility_name = "%s %s" % [tr("ui.qi"), _value.text]
	var full: bool = ratio >= 1.0
	if full != _full:
		_full = full
		_ring.color = Tokens.c("gold" if full else "jade")
		_ring.queue_redraw()
		_halo.self_modulate = Tokens.c("gold" if full else "jade", 0.9 if full else 0.5)


func surge() -> void:
	_bubbles = 1.0
	Feel.punch(self, 1.06)


func _process(delta: float) -> void:
	if is_equal_approx(level, _target) and _bubbles <= 0.0:
		return
	level = lerpf(level, _target, 1.0 - exp(-delta * 8.0))
	if absf(level - _target) < 0.001:
		level = _target
	_bubbles = maxf(_bubbles - delta * 0.8, 0.0)
	_apply()


func _apply() -> void:
	_mat.set_shader_parameter("level", level)
	_mat.set_shader_parameter("bubbles", _bubbles)
	_ring.show_ratio(level)
