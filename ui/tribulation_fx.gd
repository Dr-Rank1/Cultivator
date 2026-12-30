extends Control

## Night sky, ink clouds, and brush lightning. Never covers lane telegraphs.

var _clouds: Array[ColorRect] = []
var _bolts: Array[ColorRect] = []
var _flash: ColorRect
var _time: float = 0.0
var _slow: float = 1.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_flash = ColorRect.new()
	_flash.color = Color(InkTheme.PAPER.r, InkTheme.PAPER.g, InkTheme.PAPER.b, 0.0)
	_flash.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_flash)
	for i: int in 3:
		var cloud: ColorRect = ColorRect.new()
		cloud.color = Color(InkTheme.MIST.r, InkTheme.MIST.g, InkTheme.MIST.b, 0.16)
		cloud.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(cloud)
		_clouds.append(cloud)
		var bolt: ColorRect = ColorRect.new()
		bolt.mouse_filter = Control.MOUSE_FILTER_IGNORE
		bolt.visible = false
		var mat: ShaderMaterial = ShaderMaterial.new()
		mat.shader = load("res://ui/lightning.gdshader") as Shader
		bolt.material = mat
		add_child(bolt)
		_bolts.append(bolt)


func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	_time += delta * _slow
	var view: Vector2 = size
	if view.x <= 1.0:
		return
	for i: int in _clouds.size():
		var cloud: ColorRect = _clouds[i]
		var width: float = view.x * (0.55 + 0.1 * float(i))
		cloud.size = Vector2(width, 90.0 + float(i) * 18.0)
		if Settings.reduced_motion:
			cloud.position = Vector2(view.x * 0.1 * float(i), 40.0 + float(i) * 36.0)
		else:
			var drift: float = fmod(_time * (18.0 + float(i) * 8.0), view.x + width) - width
			cloud.position = Vector2(drift, 36.0 + float(i) * 34.0)
	_flash.color.a = maxf(_flash.color.a - delta * 1.8, 0.0)
	for bolt: ColorRect in _bolts:
		if not bolt.visible:
			continue
		var mat: ShaderMaterial = bolt.material as ShaderMaterial
		if mat == null:
			continue
		var progress: float = float(mat.get_shader_parameter("progress")) + delta * 2.4
		mat.set_shader_parameter("progress", progress)
		if progress >= 1.1:
			bolt.visible = false


func clear_bolts() -> void:
	_flash.color.a = 0.0
	for bolt: ColorRect in _bolts:
		bolt.visible = false


func strike(lanes: Array[int], near_miss: bool) -> void:
	_slow = 0.45 if near_miss and not Settings.reduced_motion else 1.0
	_flash.color.a = 0.22 if not Settings.reduced_motion else 0.08
	var view: Vector2 = size
	var lane_w: float = view.x / 3.0
	for i: int in 3:
		var bolt: ColorRect = _bolts[i]
		bolt.visible = lanes.has(i)
		if not bolt.visible:
			continue
		bolt.position = Vector2(lane_w * float(i) + lane_w * 0.25, view.y * 0.22)
		bolt.size = Vector2(lane_w * 0.5, view.y * 0.70)
		var mat: ShaderMaterial = bolt.material as ShaderMaterial
		if mat != null:
			mat.set_shader_parameter("progress", 0.0)
