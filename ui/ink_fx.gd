class_name InkFx
extends Control

## Paper grain, mist, tab wipe, and seal stamp. Honors reduced motion.

var _grain: ColorRect
var _mist: ColorRect
var _drift: float = 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_grain = _shader_rect("res://ui/paper_grain.gdshader", Color(1, 1, 1, 1))
	_mist = _shader_rect("res://ui/mist_layer.gdshader", Color(1, 1, 1, 1))
	add_child(_grain)
	add_child(_mist)


func _process(delta: float) -> void:
	var lively: bool = Settings.fx_high and not Settings.reduced_motion
	visible = lively
	if not lively or not is_visible_in_tree():
		return
	_drift = fmod(_drift + delta * 0.03, 1.0)
	var mist_mat: ShaderMaterial = _mist.material as ShaderMaterial
	if mist_mat != null:
		mist_mat.set_shader_parameter("drift", _drift)
		mist_mat.set_shader_parameter("quality", 0.55)


static func attach(host: Control) -> void:
	var fx: Control = Control.new()
	fx.set_script(load("res://ui/ink_fx.gd"))
	host.add_child(fx)


static func wipe(host: Control) -> void:
	if Settings.reduced_motion or not Settings.fx_high:
		return
	var veil: ColorRect = ColorRect.new()
	veil.color = InkTheme.PAPER
	veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	veil.z_index = 20
	var mat: ShaderMaterial = ShaderMaterial.new()
	mat.shader = load("res://ui/ink_bleed.gdshader") as Shader
	mat.set_shader_parameter("progress", 0.0)
	mat.set_shader_parameter("quality", 1.0)
	veil.material = mat
	host.add_child(veil)
	var tween: Tween = host.create_tween()
	tween.tween_method(
		func(value: float) -> void: mat.set_shader_parameter("progress", value), 0.0, 1.0, 0.16
	)
	tween.finished.connect(veil.queue_free)


static func stamp(host: Control) -> void:
	if Settings.reduced_motion or not Settings.fx_high:
		return
	var seal: ColorRect = ColorRect.new()
	seal.mouse_filter = Control.MOUSE_FILTER_IGNORE
	seal.custom_minimum_size = Vector2(72, 72)
	seal.set_anchors_preset(Control.PRESET_CENTER_RIGHT)
	seal.offset_left = -88
	seal.offset_right = -16
	seal.offset_top = -36
	seal.offset_bottom = 36
	var mat: ShaderMaterial = ShaderMaterial.new()
	mat.shader = load("res://ui/seal_stamp.gdshader") as Shader
	mat.set_shader_parameter("progress", 0.0)
	seal.material = mat
	host.add_child(seal)
	var tween: Tween = host.create_tween()
	tween.tween_method(
		func(value: float) -> void: mat.set_shader_parameter("progress", value), 0.0, 1.0, 0.18
	)
	tween.tween_interval(0.8)
	tween.finished.connect(seal.queue_free)


func _shader_rect(path: String, fill: Color) -> ColorRect:
	var rect: ColorRect = ColorRect.new()
	rect.color = fill
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var mat: ShaderMaterial = ShaderMaterial.new()
	mat.shader = load(path) as Shader
	mat.set_shader_parameter("quality", 1.0)
	rect.material = mat
	return rect
