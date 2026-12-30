extends Control

## Hit feedback: damage numbers, ink splash, slash, and optional shake.

const PORTRAIT_W: float = 280.0
const PORTRAIT_H: float = 360.0

var _slash: ColorRect
var _slash_mat: ShaderMaterial
var _shake_left: float = 0.0
var _host: Control
var _foe: TextureRect
var _you: TextureRect
var _swipe_from: Vector2 = Vector2.ZERO
var _shown_foe: String = ""


func setup(host: Control) -> void:
	_host = host
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_foe = _add_portrait(Vector2(0.28, 0.48))
	_you = _add_portrait(Vector2(0.72, 0.48))
	set_fighters("mist_fox")
	resized.connect(_fit_portraits)
	_fit_portraits()
	_slash = ColorRect.new()
	_slash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_slash.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_slash.color = Color(1, 1, 1, 0)
	_slash.visible = false
	_slash_mat = ShaderMaterial.new()
	_slash_mat.shader = load("res://ui/slash.gdshader") as Shader
	_slash.material = _slash_mat
	add_child(_slash)


func burst(at: Vector2, amount: float, element: String, overcome: bool, on_player: bool) -> void:
	_spawn_number(at, amount, element, overcome)
	if on_player:
		Haptics.hit()
	Audio.play_ui("hit")
	if Settings.reduced_motion:
		return
	_spawn_blots(at, element)
	_slash.visible = true
	_slash_mat.set_shader_parameter("ink_color", InkTheme.element_color(element))
	_slash_mat.set_shader_parameter("progress", 0.0)
	var tween: Tween = create_tween()
	tween.tween_method(_set_slash, 0.0, 1.0, 0.16)
	tween.tween_callback(func() -> void: _slash.visible = false)
	_shake_left = 0.12 if overcome else 0.08
	Game.hit_stop_frames = 3 if overcome else 2


func note_hits(
	state: CombatState, prev_player: float, prev_enemy: float, prev_stagger: bool
) -> void:
	set_fighters(state.enemy_id)
	if prev_player < 0.0:
		return
	if state.enemy.hp < prev_enemy - 0.01:
		var overcome: bool = (
			str(CombatMath.OVERCOMES.get(state.player.last_element, "")) == state.enemy.element
		)
		var width: float = _host.size.x if _host != null else size.x
		burst(
			Vector2(width * 0.5, 80.0),
			prev_enemy - state.enemy.hp,
			state.player.last_element,
			overcome,
			false
		)
	if state.player.hp < prev_player - 0.01:
		var width_p: float = _host.size.x if _host != null else size.x
		burst(
			Vector2(width_p * 0.35, 220.0),
			prev_player - state.player.hp,
			state.enemy.element,
			false,
			true
		)
	if state.enemy.staggered and not prev_stagger:
		parry_flash()


func parry_flash() -> void:
	Haptics.parry()
	Audio.play_ui("parry")
	if Settings.reduced_motion:
		return
	_shake_left = 0.06


func tick_shake(delta: float) -> void:
	if _host == null:
		return
	if Settings.reduced_motion or _shake_left <= 0.0:
		_host.position = Vector2.ZERO
		_shake_left = 0.0
		return
	_shake_left -= delta
	_host.position = Vector2(randf_range(-6.0, 6.0), randf_range(-4.0, 4.0))


func _set_slash(value: float) -> void:
	_slash_mat.set_shader_parameter("progress", value)


func handle_field_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var touch: InputEventScreenTouch = event
		if touch.pressed:
			_swipe_from = touch.position
		elif _swipe_from.distance_to(touch.position) >= 80.0:
			Game.send_combat("dodge")
	elif event is InputEventMouseButton:
		var mouse: InputEventMouseButton = event
		if mouse.pressed:
			_swipe_from = mouse.position
		elif _swipe_from.distance_to(mouse.position) >= 80.0:
			Game.send_combat("dodge")


func set_fighters(enemy_id: String) -> void:
	if enemy_id == _shown_foe:
		return
	_shown_foe = enemy_id
	if _foe != null:
		_foe.texture = ArtCatalog.portrait(enemy_id)
	if _you != null:
		_you.texture = ArtCatalog.portrait("player")


func _add_portrait(anchor: Vector2) -> TextureRect:
	var body: TextureRect = TextureRect.new()
	body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	body.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	body.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	body.anchor_left = anchor.x
	body.anchor_right = anchor.x
	body.anchor_top = anchor.y
	body.anchor_bottom = anchor.y
	body.offset_left = -PORTRAIT_W * 0.5
	body.offset_right = PORTRAIT_W * 0.5
	add_child(body)
	return body


## Shrinks portraits with the field so large text never pushes buttons off screen.
func _fit_portraits() -> void:
	var height: float = minf(PORTRAIT_H, size.y * 0.95)
	for body: TextureRect in [_foe, _you]:
		body.offset_top = -height * 0.5
		body.offset_bottom = height * 0.5


func _spawn_blots(at: Vector2, element: String) -> void:
	for i: int in 5:
		var blot: ColorRect = ColorRect.new()
		blot.mouse_filter = Control.MOUSE_FILTER_IGNORE
		blot.color = InkTheme.element_color(element)
		blot.size = Vector2(10, 10)
		blot.position = at + Vector2(float(i * 9 - 18), float((i % 3) * 8 - 8))
		add_child(blot)
		var tween: Tween = create_tween()
		tween.tween_property(blot, "modulate:a", 0.0, 0.28)
		tween.tween_callback(blot.queue_free)


func _spawn_number(at: Vector2, amount: float, element: String, overcome: bool) -> void:
	var label: Label = InkTheme.label(
		"%s %s" % [InkTheme.element_glyph(element), NumberFormat.format(amount)],
		40 if overcome else 32,
		InkTheme.element_color(element)
	)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var edge: Color = InkTheme.INK if element == "metal" else InkTheme.PAPER
	label.add_theme_color_override("font_outline_color", edge)
	label.add_theme_constant_override("outline_size", 8)
	label.position = at
	add_child(label)
	var tween: Tween = create_tween()
	var rise: Vector2 = Vector2.ZERO if Settings.reduced_motion else Vector2(0, -48)
	tween.tween_property(label, "position", at + rise, 0.45)
	tween.parallel().tween_property(label, "modulate:a", 0.0, 0.45)
	tween.tween_callback(label.queue_free)
