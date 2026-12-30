class_name TrialLane
extends FeelButton

## One lane of the thunder act. A ring closes on the ward as lightning nears.

var lane: int = 0
var _left: float = 1.0
var _bolt: ColorRect
var _flash: float = 0.0
var _ok: bool = true


func _init(index: int = 0) -> void:
	lane = index
	setup("", "ButtonBare", Callable())
	cue = ""
	accessibility_name = "%s %s" % [Ui.t("ui.lane"), Kit.num(index + 1)]
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	mouse_filter = Control.MOUSE_FILTER_STOP
	button_down.connect(_guard)
	if Tokens.budget("shaders") > 0 and not Feel.calm():
		_bolt = Ui.veil(Color.WHITE)
		var mat: ShaderMaterial = ShaderMaterial.new()
		mat.shader = load("res://ui/fx/ink_bolt.gdshader")
		mat.set_shader_parameter("tint", Tokens.c("azure-text"))
		mat.set_shader_parameter("seed", index * 5.0)
		_bolt.material = mat
		_bolt.anchor_bottom = 0.9
		_bolt.visible = false
		add_child(_bolt)


func _guard() -> void:
	if Game.send_tribulation("guard_lane", {"lane": lane}).ok:
		Feel.cue("guard")
		Feel.punch(self, 1.04)


func strike(ok: bool) -> void:
	_flash = 1.0
	_ok = ok
	_left = 1.0
	if is_visible_in_tree():
		Feel.burst(get_global_rect().position + _ward(), Tokens.c("jade" if ok else "cinnabar"), 24)


func _ward() -> Vector2:
	return Vector2(size.x * 0.5, size.y * 0.8)


func _process(delta: float) -> void:
	if Game.tribulation == null or not visible:
		return
	var s: TribulationState = Game.tribulation.state
	var want: float = TrialInfo.telegraph(s)
	_left = want if want > _left else lerpf(_left, want, 1.0 - exp(-16.0 * delta))
	_flash = maxf(_flash - delta * 2.5, 0.0)
	if _bolt != null:
		_bolt.visible = s.struck_lanes.has(lane) or _flash > 0.0
		_bolt.modulate.a = maxf(_flash, 0.35 if s.struck_lanes.has(lane) else 0.0)
	queue_redraw()


func _draw() -> void:
	if Game.tribulation == null:
		return
	var s: TribulationState = Game.tribulation.state
	var struck: bool = s.struck_lanes.has(lane)
	var guarded: bool = s.guard_left[lane] > 0
	var now: bool = struck and TrialInfo.in_window(s)
	var tone: String = "jade" if guarded else ("gold" if now else "cinnabar-text")
	var box: Rect2 = Rect2(Vector2.ZERO, size)
	var beam: Texture2D = Kit.tex("fade")
	var at: Vector2 = _ward()
	var r: float = minf(size.x * 0.3, 100.0)
	var column: Rect2 = Rect2(0, 0, size.x, at.y)
	draw_texture_rect(beam, column, false, Tokens.c("ink-night", 0.6))
	if struck:
		draw_texture_rect(beam, column, false, Tokens.c(tone, 0.35))
		draw_texture_rect(
			beam,
			column.grow_individual(-size.x * 0.3, 0, -size.x * 0.3, 0),
			false,
			Tokens.c(tone, 0.3)
		)
	else:
		draw_line(Vector2(at.x, size.y * 0.2), at, Tokens.c("text-muted", 0.15), 4.0)
	if _flash > 0.0:
		draw_texture_rect(beam, box, false, Tokens.c("jade" if _ok else "cinnabar", 0.7 * _flash))
	var halo: float = r * 2.2
	draw_texture_rect(
		Kit.tex("glow"),
		Rect2(at - Vector2(halo, halo), Vector2(halo, halo) * 2.0),
		false,
		Tokens.c(tone, 0.6) if struck or guarded else Tokens.c("ink-night", 0.8)
	)
	if struck:
		var y: float = lerpf(at.y, r, _left)
		draw_line(Vector2(at.x, 0), at, Tokens.c(tone, 0.3), 10.0)
		_icon("lightning", Vector2(at.x, y), r * 0.8, Tokens.c(tone))
		draw_arc(
			at, r * (1.0 + _left * 0.7), 0, TAU, 48, Tokens.c(tone), 12.0 if now else 6.0, true
		)
	draw_texture_rect(
		Kit.tex("round_on" if now else "round"),
		Rect2(at - Vector2(r, r), Vector2(r, r) * 2.0),
		false
	)
	if guarded:
		var k: float = float(s.guard_left[lane]) / maxf(s.window, 1.0)
		draw_arc(at, r + 14, -PI * 0.5, -PI * 0.5 + TAU * k, 48, Tokens.c("jade"), 10.0, true)
	var mark: Color = Tokens.c(tone) if struck or guarded else Tokens.c("text-muted", 0.7)
	_icon("guard", at, r * 0.55, mark)


func _icon(glyph: String, at: Vector2, r: float, c: Color) -> void:
	draw_texture_rect(Kit.icon(glyph), Rect2(at - Vector2(r, r), Vector2(r, r) * 2.0), false, c)
