class_name FeelButton
extends Button

## Every pressable control. Answers with motion, sound, and a haptic tick.

signal acted

var cue: String = "tap"
var reason: String = ""
var on_denied: Callable
var face: TextureRect
var mark: TextureRect
var caption: Label
var dot: RedDot
var _halo: NinePatchRect
var _pulse: Tween
var _round: bool = false
var _selected: bool = false
var _fresh: TextureRect


func setup(text_value: String, kind: String, on_press: Callable) -> void:
	theme_type_variation = kind
	text = text_value
	accessibility_name = text_value
	var tall: float = Tokens.px("primary" if kind == "ButtonPrimary" else "touch")
	custom_minimum_size = Vector2(Tokens.px("touch"), tall)
	mouse_filter = Control.MOUSE_FILTER_PASS
	focus_mode = Control.FOCUS_NONE
	Kit.scale_font(self, kind)
	if on_press.is_valid():
		acted.connect(on_press)
	button_down.connect(func() -> void: Feel.press(self, true))
	button_up.connect(func() -> void: Feel.press(self, false))
	pressed.connect(_on_pressed)
	if kind == "ButtonPrimary":
		set_glow(true)


## Round icon button with an optional caption underneath.
static func round_icon(
	glyph_name: String,
	title: String,
	on_press: Callable,
	extent: float = 0.0,
	show_caption: bool = true
) -> FeelButton:
	var node: FeelButton = Kit.button("", on_press, "ButtonIcon")
	var side: float = maxf(extent if extent > 0.0 else Tokens.px("icon_button"), Tokens.px("touch"))
	node._round = true
	node.accessibility_name = title
	node.custom_minimum_size = Vector2(side, side)
	node.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	node.face = Kit.picture(Kit.tex("round"))
	Kit.pin(node.face, Vector2(0.5, 0), Vector2(side, side), Vector2(0, side * 0.5))
	node.add_child(node.face)
	node.mark = Kit.glyph(glyph_name, 0, Tokens.c("gold"))
	node.face.add_child(Kit.fill(node.mark, side * 0.24))
	if show_caption and title != "":
		node.caption = Kit.line(title, "LabelScene")
		node.caption.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
		node.caption.grow_vertical = Control.GROW_DIRECTION_BEGIN
		node.caption.grow_horizontal = Control.GROW_DIRECTION_BOTH
		node.add_child(node.caption)
		var width: float = node.caption.get_combined_minimum_size().x
		var font: Font = Kit.theme().get_font("font", "LabelScene")
		var font_px: int = Settings.font_size(Tokens.font("caption"))
		width = maxf(width, font.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, font_px).x)
		node.custom_minimum_size = Vector2(maxf(side, width + 8), side + font.get_height(font_px))
	return node


func say(text_value: String) -> void:
	if text != text_value:
		text = text_value
		accessibility_name = text_value


## Blocks the action. A tap shakes and explains why.
func block(why: String, locked: bool = false) -> void:
	reason = why
	var off: bool = why != ""
	if _round:
		face.texture = Kit.tex("round_off" if off else ("round_on" if _selected else "round"))
		mark.modulate.a = Tokens.px("dim") if off else 1.0
		var lock: Node = face.get_node_or_null("Lock")
		if lock != null:
			lock.free()
		if off and locked:
			var badge: TextureRect = Kit.glyph("lock", 40, Tokens.c("text-light"))
			badge.name = "Lock"
			Kit.pin(badge, Vector2(0.85, 0.85), Vector2(40, 40))
			face.add_child(badge)
	elif theme_type_variation == &"ButtonPrimary":
		_restyle(off, "btn_primary_off", 44)
		set_glow(not off)
	elif (
		theme_type_variation
		in [&"ButtonSecondary", &"ButtonClaim", &"ButtonDanger", &"ButtonSelected"]
	):
		_restyle(off, "btn_secondary_off", 28)
	else:
		self_modulate.a = Tokens.px("dim") if off else 1.0


func select(on: bool) -> void:
	_selected = on
	if _round:
		face.texture = Kit.tex("round_on" if on else "round")
	elif theme_type_variation in [&"ChipButton", &"ChipButtonOn"]:
		theme_type_variation = "ChipButtonOn" if on else "ChipButton"
	elif theme_type_variation in [&"ButtonSecondary", &"ButtonSelected"]:
		theme_type_variation = "ButtonSelected" if on else "ButtonSecondary"


func set_dot(count: int) -> void:
	if dot == null:
		if count <= 0:
			return
		dot = RedDot.new()
		(face if _round else self).add_child(dot)
	dot.show_count(count)


func set_new(on: bool) -> void:
	if _fresh == null and on:
		_fresh = Kit.picture(Kit.tex("new"))
		Kit.pin(_fresh, Vector2(1, 0), Vector2(32, 32), Vector2(-14, 14))
		(face if _round else self).add_child(_fresh)
	if _fresh != null:
		_fresh.visible = on


func set_glow(on: bool) -> void:
	if _halo == null and on:
		_halo = NinePatchRect.new()
		_halo.texture = Kit.tex("halo")
		_halo.patch_margin_left = 60
		_halo.patch_margin_right = 60
		_halo.patch_margin_top = 60
		_halo.patch_margin_bottom = 60
		_halo.show_behind_parent = true
		_halo.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_halo.self_modulate = Tokens.c("gold", 0.8)
		Kit.fill(_halo, -42)
		add_child(_halo)
	if _halo == null:
		return
	_halo.visible = on
	if _pulse != null:
		_pulse.kill()
		_pulse = null
	if on and not Settings.reduced_motion:
		_pulse = Feel.loop(_halo, "modulate:a", 0.6, 1.0, Tokens.t("pulse"))


func _restyle(off: bool, file: String, margin: int) -> void:
	for key: String in ["normal", "hover", "pressed", "hover_pressed"]:
		if off:
			var box: StyleBoxTexture = (
				Kit.theme().get_stylebox("normal", theme_type_variation).duplicate()
			)
			box.texture = Kit.tex(file)
			box.set_texture_margin_all(margin)
			add_theme_stylebox_override(key, box)
		else:
			remove_theme_stylebox_override(key)
	for key: String in [
		"font_color",
		"font_hover_color",
		"font_pressed_color",
		"font_hover_pressed_color",
		"icon_normal_color"
	]:
		if off:
			add_theme_color_override(key, Tokens.c("text-muted"))
		else:
			remove_theme_color_override(key)


func _on_pressed() -> void:
	if reason != "":
		Feel.deny(self)
		Feel.toast(reason, "error")
		if on_denied.is_valid():
			on_denied.call()
		return
	if cue != "":
		Feel.cue(cue)
	Feel.buzz("tap")
	acted.emit()
