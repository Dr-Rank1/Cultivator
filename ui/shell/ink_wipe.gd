class_name InkWipe
extends ColorRect

## Brush-stroke reveal over a new screen. Never blocks input, so a tap goes straight through.

var _mat: ShaderMaterial
var _tween: Tween


func _ready() -> void:
	Kit.fill(self)
	z_index = 30
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	color = Tokens.c("ink-night")
	_mat = ShaderMaterial.new()
	_mat.shader = load("res://ui/fx/ink_wipe.gdshader")
	_mat.set_shader_parameter("mask", Kit.tex("mask_wipe"))
	_mat.set_shader_parameter("ink", Tokens.c("ink-night"))
	visible = false


func play() -> void:
	if _tween != null:
		_tween.kill()
	visible = true
	_tween = Ui.tween(self)
	if Feel.calm() or Tokens.budget("shaders") <= 0:
		material = null
		modulate.a = 0.8
		_tween.tween_property(self, "modulate:a", 0.0, Tokens.t("fade") * 2.0)
	else:
		material = _mat
		modulate.a = 1.0
		_sweep(0.25)
		_tween.tween_method(_sweep, 0.25, 1.0, Tokens.t("wipe"))
	_tween.tween_callback(hide)


func _sweep(value: float) -> void:
	_mat.set_shader_parameter("progress", value)
