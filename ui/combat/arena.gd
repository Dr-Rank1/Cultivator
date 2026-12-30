class_name Arena
extends Control

## The foe as an ink silhouette inside a contracting telegraph ring, plus hit effects.

var sim: CombatSim
var kind: String = "single"
var _body: TextureRect
var _rim: TextureRect
var _aura: TextureRect
var _crown: TextureRect
var _over: Control
var _badge: Control
var _icon: TextureRect
var _left: float = 1.0
var _time: float = 0.0
var _marks: Array[Dictionary] = []
var _from: Vector2 = Vector2.ZERO
var _side: float = 400.0
var _slot: int = 0


func _init(duel: CombatSim = null) -> void:
	sim = duel
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	custom_minimum_size.y = 240
	mouse_filter = Control.MOUSE_FILTER_STOP
	gui_input.connect(_swipe)
	var tex: Texture2D = Kit.icon(Look.beast(sim.state.enemy_id))
	var tone: Color = Tokens.element(sim.state.enemy.element)
	_aura = Kit.glow(Tokens.element(sim.state.enemy.element, 0.55))
	if CombatInfo.is_boss(Game.content, sim.state.enemy_id):
		_aura.self_modulate = Tokens.c("cinnabar", 0.6)
		_crown = Kit.picture(Kit.tex("runes"))
		_crown.self_modulate = Tokens.c("cinnabar-text", 0.45)
		add_child(_crown)
		Ui.spin(_crown, 30.0)
	_rim = Kit.picture(tex)
	_rim.self_modulate = tone
	_body = Kit.picture(tex)
	_body.self_modulate = Tokens.c("ink-night")
	for node: Control in [_aura, _rim, _body]:
		node.offset_transform_enabled = true
		add_child(node)
	_over = Ui.area()
	_over.draw.connect(_paint)
	add_child(Kit.fill(_over))
	_badge = Kit.picture(Kit.tex("round"))
	_icon = Kit.glyph("attack", 0, Tokens.c("cinnabar-text"))
	_badge.add_child(Kit.fill(_icon, 28))
	add_child(_badge)
	resized.connect(_fit)


func _fit() -> void:
	_side = minf(minf(size.x * 0.62, (size.y - 80.0) * 0.78), 620.0)
	var mid: Vector2 = center()
	_place(_aura, mid, _side * 1.9)
	if _crown != null:
		_place(_crown, mid, _side * 1.3)
	_place(_rim, mid, _side * 1.06)
	_place(_body, mid, _side)
	_place(_badge, mid + Vector2(0, -_side * 0.6), 128)


func center() -> Vector2:
	return Vector2(size.x * 0.5, size.y * 0.5 + 40.0)


func _place(node: Control, at: Vector2, side: float) -> void:
	node.size = Vector2(side, side)
	node.position = at - node.size * 0.5


func announce(next: String) -> void:
	kind = next
	_icon.texture = Kit.icon(str(Look.of("intents", kind, "attack")))
	_icon.self_modulate = _tone()
	_left = 1.0
	Feel.punch(_badge, 1.3)


func _tone() -> Color:
	return Tokens.c("cinnabar-text" if CombatInfo.harms(kind) else "jade")


func _process(delta: float) -> void:
	if sim == null:
		return
	_time += delta
	var want: float = CombatInfo.telegraph(sim)
	_left = want if want > _left else lerpf(_left, want, 1.0 - exp(-18.0 * delta))
	_badge.modulate.a = 0.3 if sim.state.enemy.staggered else 1.0
	if not Feel.calm():
		var bob: Vector2 = Vector2(0, sin(_time * 2.0) * 8.0)
		_rim.offset_transform_position = _rim.offset_transform_position.lerp(bob, 0.2)
		_body.offset_transform_position = _rim.offset_transform_position
	for i: int in range(_marks.size() - 1, -1, -1):
		_marks[i]["t"] += delta
		if _marks[i]["t"] > 0.4:
			_marks.remove_at(i)
	_over.queue_redraw()


func _paint() -> void:
	var mid: Vector2 = center()
	var inner: float = _side * 0.5
	var live: bool = sim.state.outcome == "ongoing" and not sim.state.enemy.staggered
	if live:
		var open: bool = CombatInfo.parry_open(sim) and CombatInfo.harms(kind)
		var tone: Color = Tokens.c("gold") if open else _tone()
		_over.draw_arc(mid, inner, 0, TAU, 72, Color(tone, 0.35), 4.0, true)
		var r: float = inner + _side * 0.2 * _left
		_over.draw_arc(mid, r, 0, TAU, 72, Tokens.c("ink-night", 0.6), 18.0, true)
		_over.draw_arc(mid, r, 0, TAU, 72, tone, 16.0 if open else 9.0, true)
		if kind == "area":
			_over.draw_arc(mid, r + 22.0, 0, TAU, 72, Color(tone, 0.6), 5.0, true)
	var eye: Color = Tokens.element(sim.state.enemy.element)
	var bob: Vector2 = _body.offset_transform_position
	for s: float in [-1.0, 1.0]:
		var at: Vector2 = mid + bob + Vector2(s * _side * 0.09, -_side * 0.06)
		var g: float = _side * 0.09
		_over.draw_texture_rect(
			Kit.tex("glow"), Rect2(at - Vector2(g, g), Vector2(g, g) * 2.0), false, eye
		)
		_over.draw_line(
			at + Vector2(s * 14, -8), at - Vector2(s * 12, -4), Tokens.c("text-light"), 7.0, true
		)
	for m: Dictionary in _marks:
		var k: float = m["t"] / 0.4
		var c: Color = m["c"]
		c.a = 1.0 - k
		if m["ring"]:
			_over.draw_arc(
				m["at"], lerpf(60, _side * 0.8, k), 0, TAU, 64, c, 20.0 * (1.0 - k) + 2, true
			)
		else:
			var a: float = m["a"]
			var reach: float = _side * 0.7
			_over.draw_arc(
				m["at"] + Vector2.from_angle(a + PI * 0.5) * reach * 0.8,
				reach,
				a - PI * 0.5 - 0.7,
				a - PI * 0.5 - 0.7 + 1.4 * minf(k * 3.0, 1.0),
				24,
				c,
				m["w"] * (1.0 - k) + 2.0,
				true
			)


func strike(element: String, amount: float, share: float, strong: bool) -> void:
	var c: Color = Tokens.element(element)
	var mid: Vector2 = center()
	Audio.play_ui("hit")
	_slot = (_slot + 1) % 4
	var lane: Vector2 = Vector2(-1.0 if _slot % 2 == 0 else 1.0, floorf(_slot / 2.0) - 0.8)
	number(
		mid + lane * Vector2(minf(_side * 0.5, 300.0), 160.0) + Vector2(0, 80),
		Kit.num(maxf(roundf(amount), 1)),
		c,
		share,
		strong
	)
	if Feel.calm():
		return
	_rim.offset_transform_position = Vector2(randf_range(-24, 24), -16)
	var a: float = randf_range(-0.9, 0.9)
	_marks.append({"t": 0.0, "c": c, "at": mid, "a": a, "w": 26.0 + share * 200.0, "ring": false})
	if strong:
		_marks.append(
			{"t": 0.0, "c": Tokens.c("gold"), "at": mid, "a": a + 1.5, "w": 44.0, "ring": false}
		)
		Feel.hit_stop(70)
		Feel.shake(12.0)
	Feel.burst(get_global_rect().position + mid, c, 18 if strong else 8)


func hurt(amount: float, share: float) -> void:
	Feel.hit()
	Audio.play_ui("hit")
	number(
		Vector2(size.x * randf_range(0.3, 0.7), size.y - 80),
		"-" + Kit.num(maxf(roundf(amount), 1)),
		Tokens.c("cinnabar-text"),
		share,
		false
	)
	if share >= Look.tune("heavy_hit"):
		Feel.shake(18.0)
		Feel.flash(Tokens.c("cinnabar", 0.25))


func callout(text: String, tone: String, ring: bool = false) -> void:
	var at: Vector2 = Vector2(size.x * 0.5, size.y * 0.82)
	number(at, text, Tokens.c(tone), 0.1, false)
	if ring and not Feel.calm():
		_marks.append(
			{"t": 0.0, "c": Tokens.c(tone), "at": center(), "a": 0.0, "w": 0.0, "ring": true}
		)
		Feel.flash(Tokens.c(tone, 0.3))


func number(at: Vector2, text: String, c: Color, share: float, strong: bool) -> void:
	if get_child_count() > 24:
		return
	var label: Label = Kit.line(text, "LabelTitle")
	label.add_theme_font_size_override(
		"font_size", int(clampf(48 + share * 300, 48, 88)) + (16 if strong else 0)
	)
	label.add_theme_color_override("font_color", c.lerp(Tokens.c("text-light"), 0.45))
	label.add_theme_color_override("font_outline_color", Tokens.c("ink-night"))
	label.add_theme_constant_override("outline_size", 20)
	label.size = Vector2(600, 140)
	label.position = at - label.size * 0.5
	add_child(label)
	var tw: Tween = label.create_tween().set_parallel()
	if not Feel.calm():
		var drift: float = signf(at.x - size.x * 0.5) * 40.0
		tw.tween_property(label, "position:x", label.position.x + drift, 0.8)
		(
			tw
			. tween_property(label, "position:y", label.position.y - 140, 0.35)
			. set_trans(Tween.TRANS_QUAD)
			. set_ease(Tween.EASE_OUT)
		)
		tw.tween_property(label, "position:y", label.position.y - 100, 0.45).set_delay(0.35)
	tw.tween_property(label, "modulate:a", 0.0, 0.3).set_delay(0.5)
	tw.chain().tween_callback(label.queue_free)


func enrage() -> void:
	_aura.self_modulate = Tokens.c("cinnabar", 0.95)
	if _crown != null:
		_crown.self_modulate = Tokens.c("cinnabar-text", 0.9)


func _swipe(event: InputEvent) -> void:
	var click: InputEventMouseButton = event as InputEventMouseButton
	if click == null or click.button_index != MOUSE_BUTTON_LEFT:
		return
	if click.pressed:
		_from = click.position
	elif _from.distance_to(click.position) >= Look.tune("swipe"):
		Game.send_combat("dodge")
