class_name Sitter
extends Control

## The meditating cultivator with aura, inward motes, and breath ripples.

var tint: Color = Tokens.c("jade")
var breathing: bool = false
var phase: float = 0.0
var _body: TextureRect
var _aura: TextureRect
var _fx: Control
var _time: float = 0.0
var _ripples: Array[Array] = []
var _period: float = 2.4


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	custom_minimum_size.y = 420
	_period = Game.content.tuning_float("breath_period_s", 2.4)
	var seat: Vector2 = Vector2(0.4, 1.0)
	var melt: TextureRect = Ui.fade(Tokens.c("ink-night"), 1.0, 1.0)
	melt.offset_top = -200
	melt.offset_bottom = 200
	melt.offset_left = -40
	melt.offset_right = 40
	add_child(melt)
	var ground: ColorRect = Ui.veil(Tokens.c("ink-night"))
	ground.anchor_top = 1.0
	ground.offset_top = 199
	ground.offset_bottom = 900
	ground.offset_left = -40
	ground.offset_right = 40
	add_child(ground)
	for i: int in 2:
		var mound: TextureRect = Kit.picture(Kit.tex("glow"))
		mound.stretch_mode = TextureRect.STRETCH_SCALE
		mound.self_modulate = Tokens.c("ink-night")
		add_child(Kit.pin(mound, seat, Vector2(1300, 360), Vector2(0, 20)))
	_aura = Kit.glow(tint)
	add_child(Kit.pin(_aura, seat, Vector2(760, 760), Vector2(0, -220)))
	Ui.pulse(_aura, 0.55, 1.0, Tokens.t("breath"))
	_body = Kit.picture(Kit.art("cultivator"))
	add_child(Kit.pin(_body, seat, Vector2(440, 440), Vector2(0, -210)))
	if not Settings.reduced_motion:
		_body.offset_transform_enabled = true
		_body.offset_transform_pivot_ratio = Vector2(0.5, 1.0)
		var k: float = 1.0 + Tokens.t("breath_scale")
		Feel.loop(_body, "offset_transform_scale", Vector2.ONE, Vector2(1.0, k), Tokens.t("breath"))
	_fx = Ui.area()
	_fx.draw.connect(_draw_fx)
	add_child(Kit.fill(_fx))


func set_root(element: String) -> void:
	tint = Tokens.element(element)
	_aura.self_modulate = Tokens.element(element, 0.55)


func dantian() -> Vector2:
	return Vector2(size.x * 0.4, size.y - 150.0)


func ripple(grade: String) -> void:
	var tones: Dictionary = {"perfect": "gold", "good": "jade", "miss": "text-muted"}
	_ripples.append([0.0, Tokens.c(tones.get(grade, "jade")), 1.0 if grade == "perfect" else 0.6])
	if grade == "perfect":
		Feel.burst(global_position + dantian(), Tokens.c("gold"), 24)
	_fx.queue_redraw()


func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	_time += delta
	if breathing:
		phase = fmod(phase + delta / _period, 1.0)
	for r: Array in _ripples:
		r[0] = float(r[0]) + delta * 1.4
	_ripples = _ripples.filter(func(r: Array) -> bool: return float(r[0]) < 1.0)
	if breathing or not _ripples.is_empty() or not Settings.reduced_motion:
		_fx.queue_redraw()


func _draw_fx() -> void:
	var core: Vector2 = dantian()
	var mote: Texture2D = Kit.tex("glow")
	var pool: Vector2 = core + Vector2(0, 120)
	_fx.draw_texture_rect(
		mote, Rect2(pool - Vector2(360, 90), Vector2(720, 180)), false, Color(tint, 0.5)
	)
	_fx.draw_set_transform(pool, 0.0, Vector2(1.0, 0.2))
	_fx.draw_arc(Vector2.ZERO, 240, 0, TAU, 64, Color(tint, 0.6), 8.0, true)
	_fx.draw_arc(Vector2.ZERO, 190, 0, TAU, 64, Color(tint, 0.3), 6.0, true)
	_fx.draw_set_transform(Vector2.ZERO)
	_fx.draw_texture_rect(mote, Rect2(core - Vector2(70, 70), Vector2(140, 140)), false, tint)
	if not Settings.reduced_motion:
		var count: int = mini(int(Look.tune("motes")), Tokens.budget("idle"))
		for i: int in count:
			var k: float = fmod(_time * Look.tune("mote_speed") + float(i) * 0.618, 1.0)
			var a: float = float(i) * 2.4 + k * TAU * 1.2
			var r: float = (1.0 - k) * 420.0
			var at: Vector2 = core + Vector2(cos(a) * r, sin(a) * r * 0.45 - (1.0 - k) * 80.0)
			var s: float = 18.0 + 22.0 * sin(k * PI)
			_fx.draw_texture_rect(
				mote,
				Rect2(at - Vector2(s, s), Vector2(s, s) * 2.0),
				false,
				Color(tint.lightened(0.4), sin(k * PI))
			)
	if breathing:
		var near: float = minf(phase, 1.0 - phase) * 2.0
		var hot: bool = CultivationMath.breath_grade(phase, Game.content) != "miss"
		var c: Color = Tokens.c("gold" if hot else "jade")
		_fx.draw_arc(core, 170, 0, TAU, 72, Tokens.c("ink-night", 0.7), 16.0, true)
		_fx.draw_arc(core, 170, 0, TAU, 72, c, 8.0, true)
		_fx.draw_arc(core, 170 + near * 220.0, 0, TAU, 72, Tokens.c("text-light", 0.9), 6.0, true)
	for r: Array in _ripples:
		var k: float = r[0]
		var c: Color = r[1]
		var reach: float = 200.0 if Settings.reduced_motion else 170.0 + k * 500.0 * float(r[2])
		_fx.draw_arc(core, reach, 0, TAU, 72, Color(c, 1.0 - k), 14.0 * (1.0 - k) + 2.0, true)
