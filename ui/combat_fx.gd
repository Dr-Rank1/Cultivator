extends Control

## Hit feedback: damage numbers, ink splash, slash, and optional shake.

var _slash: ColorRect
var _slash_mat: ShaderMaterial
var _shake_left: float = 0.0
var _host: Control


func setup(host: Control) -> void:
	_host = host
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_add_silhouette(tr("ui.foe"), Vector2(0.50, 0.28), InkTheme.CINNABAR)
	_add_silhouette(tr("ui.you"), Vector2(0.50, 0.72), InkTheme.JADE)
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
	_spawn_blots(at, element)
	_slash.visible = true
	_slash_mat.set_shader_parameter("ink_color", InkTheme.element_color(element))
	_slash_mat.set_shader_parameter("progress", 0.0)
	var tween: Tween = create_tween()
	tween.tween_method(_set_slash, 0.0, 1.0, 0.16)
	tween.tween_callback(func() -> void: _slash.visible = false)
	if Settings.reduced_motion:
		return
	_shake_left = 0.12 if overcome else 0.08
	Game.hit_stop_frames = 3 if overcome else 2
	if on_player:
		Haptics.hit()


func note_hits(
	state: CombatState, prev_player: float, prev_enemy: float, prev_stagger: bool
) -> void:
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


func _add_silhouette(caption: String, anchor: Vector2, fill: Color) -> void:
	var body: Panel = Panel.new()
	body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	body.custom_minimum_size = Vector2(120, 120)
	body.anchor_left = anchor.x
	body.anchor_right = anchor.x
	body.anchor_top = anchor.y
	body.anchor_bottom = anchor.y
	body.offset_left = -60
	body.offset_right = 60
	body.offset_top = -60
	body.offset_bottom = 60
	var box: StyleBoxFlat = StyleBoxFlat.new()
	box.bg_color = Color(fill.r, fill.g, fill.b, 0.35)
	box.border_color = InkTheme.PAPER
	box.set_border_width_all(2)
	box.set_corner_radius_all(60)
	body.add_theme_stylebox_override("panel", box)
	add_child(body)
	var label: Label = InkTheme.label(caption, 28, InkTheme.PAPER)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	body.add_child(label)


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
	label.position = at
	add_child(label)
	var tween: Tween = create_tween()
	tween.tween_property(label, "position", at + Vector2(0, -48), 0.45)
	tween.parallel().tween_property(label, "modulate:a", 0.0, 0.45)
	tween.tween_callback(label.queue_free)
