class_name FeelFx
extends Control

## Pooled particles, flying icons, and flashes on the top layer.

var _pool: Array[CPUParticles2D] = []
var _busy: Array[int] = []
var _next: int = 0
var _veil: ColorRect


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_veil = ColorRect.new()
	_veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_veil.visible = false
	add_child(_veil)


func live() -> int:
	var total: int = 0
	for i: int in _pool.size():
		if Time.get_ticks_msec() < _busy[i]:
			total += _pool[i].amount
	return total


func burst(at: Vector2, color: Color, amount: int) -> void:
	if Settings.reduced_motion:
		return
	var cap: int = mini(Tokens.budget("burst"), int(Tokens.data().get("particle_cap", 150)))
	var count: int = mini(amount, cap - live())
	if count <= 0:
		return
	if _pool.size() < int(Tokens.data().get("pool", 8)):
		_pool.append(_emitter())
		_busy.append(0)
		_next = _pool.size() - 1
	else:
		_next = (_next + 1) % _pool.size()
	var emitter: CPUParticles2D = _pool[_next]
	emitter.position = at
	emitter.amount = count
	emitter.color = color
	emitter.restart()
	emitter.emitting = true
	_busy[_next] = Time.get_ticks_msec() + int(emitter.lifetime * 1000.0)


func fly(from: Vector2, to: Vector2, texture: Texture2D, count: int, done: Callable) -> void:
	for i: int in count:
		var mote: TextureRect = Kit.picture(texture, Vector2(48, 48))
		mote.size = Vector2(48, 48)
		mote.modulate = Tokens.c("gold")
		mote.position = from - mote.size * 0.5
		add_child(mote)
		var bend: Vector2 = (from + to) * 0.5 + Vector2((i - count * 0.5) * 60.0, -120.0)
		var tween: Tween = mote.create_tween().set_ignore_time_scale(true)
		tween.tween_interval(0.04 * i)
		(
			tween
			. tween_method(
				func(k: float) -> void:
					mote.position = from.lerp(bend, k).lerp(bend.lerp(to, k), k) - mote.size * 0.5,
				0.0,
				1.0,
				Tokens.t("claim")
			)
			. set_trans(Tween.TRANS_SINE)
			. set_ease(Tween.EASE_IN_OUT)
		)
		if i == 0:
			tween.tween_callback(done)
		tween.tween_callback(mote.queue_free)


func flash(color: Color, soft: bool) -> void:
	_veil.color = color
	_veil.visible = true
	_veil.modulate.a = 0.4 if soft else 1.0
	var tween: Tween = _veil.create_tween().set_ignore_time_scale(true)
	tween.tween_property(_veil, "modulate:a", 0.0, Tokens.t("fade" if soft else "flash"))
	tween.tween_callback(_veil.hide)


func _emitter() -> CPUParticles2D:
	var emitter: CPUParticles2D = CPUParticles2D.new()
	emitter.texture = Kit.tex("mote")
	emitter.one_shot = true
	emitter.emitting = false
	emitter.explosiveness = 0.95
	emitter.lifetime = 0.8
	emitter.spread = 180.0
	emitter.initial_velocity_min = 300.0
	emitter.initial_velocity_max = 900.0
	emitter.damping_min = 300.0
	emitter.damping_max = 500.0
	emitter.gravity = Vector2(0, 240)
	emitter.scale_amount_min = 0.8
	emitter.scale_amount_max = 1.8
	var ramp: Gradient = Gradient.new()
	ramp.set_color(0, Color(1, 1, 1, 1))
	ramp.set_color(1, Color(1, 1, 1, 0))
	emitter.color_ramp = ramp
	var glow: CanvasItemMaterial = CanvasItemMaterial.new()
	glow.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	emitter.material = glow
	add_child(emitter)
	return emitter
