class_name HomeScene
extends Control

## Five parallax layers behind the home screen.

var _layers: Array[Control] = []
var _far: TextureRect
var _near: TextureRect
var _mist: Array[TextureRect] = []
var _light: TextureRect
var _glyph: Label
var _time: float = 0.0
var _tilt: Vector2 = Vector2.ZERO
var _bg: String = ""


func _init() -> void:
	Kit.fill(self)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip_contents = true
	_far = _layer(Ui.cover(null))
	var sky: TextureRect = _layer(Ui.cover(Look.night("stars")))
	sky.anchor_bottom = 0.5
	_glyph = Ui.brush("", 560, Tokens.c("text-light", 0.16))
	add_child(Kit.pin(_glyph, Vector2(0.62, 0.3), Vector2(600, 600)))
	_near = _layer(Ui.cover(null))
	_near.anchor_top = 0.3
	_near.anchor_bottom = 0.8
	var bands: Control = _layer(Ui.area())
	for i: int in 3:
		var band: TextureRect = Kit.picture(Kit.tex("mist"))
		band.stretch_mode = TextureRect.STRETCH_SCALE
		band.self_modulate = Tokens.c("text-light", 0.22)
		Kit.pin(band, Vector2(0.3 * i + 0.2, 0.42 + 0.1 * i), Vector2(1300, 300))
		bands.add_child(band)
		_mist.append(band)
	var front: Control = _layer(Ui.area())
	var pine: TextureRect = Kit.picture(Look.night("pine"))
	front.add_child(Kit.pin(pine, Vector2(0.0, 0.42), Vector2(420, 620), Vector2(90, 0)))
	_light = Kit.glow(Tokens.c("gold", 0.35))
	_light.modulate.a = 0.0
	add_child(Kit.fill(_light, -200))
	add_child(Ui.fade(Tokens.c("ink-night"), 0.0, 0.22, true))
	add_child(Ui.fade(Tokens.c("ink-night"), 0.5, 0.75))
	var floor_fill: ColorRect = Ui.veil(Tokens.c("ink-night"))
	floor_fill.anchor_top = 0.75
	add_child(floor_fill)


func _layer(node: Control) -> Control:
	Kit.fill(node, -48)
	node.offset_transform_enabled = true
	add_child(node)
	_layers.append(node)
	return node


func show_realm(realm_id: String) -> void:
	var bg: String = Look.realm(realm_id, "bg")
	if bg == _bg:
		return
	_bg = bg
	_far.texture = Look.night(bg)
	_near.texture = Look.night(bg + "_near")
	_glyph.text = Look.realm(realm_id, "glyph")


func brighten(on: bool) -> void:
	var tw: Tween = Ui.tween(self).set_parallel()
	tw.tween_property(_light, "modulate:a", 1.0 if on else 0.0, 0.6)
	var k: float = 1.35 if on else 1.0
	tw.tween_property(_far, "self_modulate", Color(k, k, k), 0.6)


func _process(delta: float) -> void:
	var moving: int = Tokens.budget("layers")
	if Settings.reduced_motion or moving <= 0 or not is_visible_in_tree():
		return
	_time += delta
	if Settings.tilt:
		var spin: Vector3 = Input.get_gyroscope()
		var reach: float = Look.tune("tilt")
		_tilt = (_tilt + Vector2(spin.y, spin.x) * delta * reach * 2.0).limit_length(reach)
		_tilt = _tilt.lerp(Vector2.ZERO, delta * 0.5)
	var drift: float = Look.tune("drift")
	var speed: float = Look.tune("drift_speed")
	for i: int in _layers.size():
		if _layers.size() - i > moving:
			continue
		var depth: float = float(i + 1) / float(_layers.size())
		var x: float = sin(_time * speed * TAU * 0.5) * drift * depth * 1.5
		_layers[i].offset_transform_position = Vector2(x, 0) + _tilt * depth
	for i: int in _mist.size():
		_mist[i].offset_transform_enabled = true
		_mist[i].offset_transform_position.x = sin(_time * (0.1 + 0.04 * i) + i * 2.0) * 160.0
