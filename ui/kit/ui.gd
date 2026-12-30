# gdlint: disable=max-public-methods
class_name Ui
extends RefCounted

## Composite builders on top of Kit.


static func t(key: String, args: Variant = null) -> String:
	return Kit.tr_f(key, args) if key != "" else ""


## A pressable wrapper around any content.
static func tap(content: Control, title: String, on_press: Callable) -> FeelButton:
	var node: FeelButton = Kit.button("", on_press, "ButtonBare")
	node.accessibility_name = title
	ignore(content)
	node.add_child(Kit.fill(content))
	var fit: Callable = func() -> void:
		var need: Vector2 = content.get_combined_minimum_size()
		node.custom_minimum_size = need.max(Vector2.ONE * Tokens.px("touch"))
	content.minimum_size_changed.connect(fit)
	fit.call()
	return node


static func ignore(node: Node) -> void:
	if node is Control:
		(node as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
	for child: Node in node.get_children():
		ignore(child)


static func expand(node: Control, vertical: bool = false) -> Control:
	node.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if vertical:
		node.size_flags_vertical = Control.SIZE_EXPAND_FILL
	return node


static func area(height: float = 0.0) -> Control:
	var node: Control = Control.new()
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	node.custom_minimum_size.y = height
	node.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if height <= 0.0:
		node.size_flags_vertical = Control.SIZE_EXPAND_FILL
	return node


static func veil(color: Color) -> ColorRect:
	var node: ColorRect = ColorRect.new()
	node.color = color
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	Kit.fill(node)
	return node


static func cover(texture: Texture2D) -> TextureRect:
	var node: TextureRect = Kit.picture(texture)
	node.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	Kit.fill(node)
	return node


## Gradient that is solid at the bottom, or at the top when flipped.
static func fade(color: Color, top: float, bottom: float, flip: bool = false) -> TextureRect:
	var node: TextureRect = Kit.picture(Kit.tex("fade"))
	node.stretch_mode = TextureRect.STRETCH_SCALE
	node.self_modulate = color
	node.flip_v = flip
	Kit.fill(node)
	node.anchor_top = top
	node.anchor_bottom = bottom
	return node


static func brush(glyph: String, px: int, color: Color) -> Label:
	var node: Label = Kit.line(glyph, "LabelGlyph")
	node.remove_meta("base_font")
	node.add_theme_font_size_override("font_size", px)
	node.add_theme_color_override("font_color", color)
	node.accessibility_name = ""
	return node


## A label over scenery, on a scrim.
static func scrim(text: String, role: String = "LabelChip") -> PanelContainer:
	var node: PanelContainer = Kit.panel("Scrim", Kit.line(text, role))
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	node.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	node.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return node


static func text_of(node: Control) -> Label:
	return node.find_child("Text", true, false) as Label


static func set_text(node: Control, text: String) -> void:
	var target: Label = node as Label
	if target == null:
		target = text_of(node)
		if target == null:
			target = node.get_child(0) as Label
	if target != null and target.text != text:
		target.text = text
		target.accessibility_name = text


## Sets a number on a label and counts to it when it changes.
static func count(label: Label, value: float, pattern: String = "%s") -> void:
	var before: float = float(label.get_meta("value", value))
	var seen: bool = label.has_meta("value")
	label.set_meta("value", value)
	if seen and is_equal_approx(before, value):
		return
	if seen:
		Feel.count_up(label, before, value, pattern)
	else:
		label.text = pattern % Kit.num(value)


static func heading(text: String) -> Label:
	return Kit.label(text, "LabelHeading")


static func note(text: String, center: bool = false) -> Label:
	return Kit.label(text, "LabelMuted", center)


static func primary(text: String, on_press: Callable, why: String = "") -> FeelButton:
	var node: FeelButton = Kit.primary(text, on_press)
	node.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if why != "":
		node.block(why)
	return node


static func button(
	text: String, on_press: Callable, glyph: String = "", kind: String = "ButtonSecondary"
) -> FeelButton:
	var node: FeelButton = Kit.button(text, on_press, kind, glyph)
	node.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	node.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return node


static func bar(kind: String, ratio: float, height: float = 0.0) -> ProgressBarFancy:
	var node: ProgressBarFancy = ProgressBarFancy.new(kind, height)
	node.show_ratio(ratio, true)
	return node


static func stat(
	glyph: String, title: String, value: String, tone: String = "gold"
) -> HBoxContainer:
	var shown: Label = Kit.line(value, "LabelGold")
	shown.name = "Text"
	return Kit.row([Kit.glyph(glyph, 40, Tokens.c(tone)), Kit.label(title, "LabelMuted"), shown])


## Empty state with an illustration and a next step.
static func empty(
	glyph: String, text: String, action: String = "", on_press: Callable = Callable()
) -> VBoxContainer:
	var stage: Control = area(280)
	stage.add_child(Kit.pin(Kit.glow(Tokens.c("jade", 0.35)), Vector2(0.5, 0.5), Vector2(420, 420)))
	stage.add_child(
		Kit.pin(Kit.glyph(glyph, 0, Tokens.c("text-muted")), Vector2(0.5, 0.5), Vector2(180, 180))
	)
	var box: VBoxContainer = Kit.col([Kit.spacer(32), stage, note(text, true)], 24)
	if action != "":
		box.add_child(Kit.pad(button(action, on_press, "next"), 160))
	return box


static func shortcuts(buttons: Array) -> HBoxContainer:
	var box: HBoxContainer = Kit.row([], 8, true)
	for node: Control in buttons:
		var cell: CenterContainer = CenterContainer.new()
		cell.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cell.add_child(node)
		box.add_child(cell)
	return box


static func center(node: Control) -> CenterContainer:
	var box: CenterContainer = CenterContainer.new()
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(node)
	return box


## Framed portrait.
static func portrait(texture: Texture2D, extent: float) -> PanelContainer:
	var pic: TextureRect = Kit.picture(texture, Vector2(extent, extent))
	pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	var frame: PanelContainer = Kit.panel("RowCardOn", pic)
	frame.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	frame.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return frame


static func tween(node: Node) -> Tween:
	return node.create_tween().set_ignore_time_scale(true)


## Spins a control forever around its center.
static func spin(node: Control, seconds: float) -> void:
	if Settings.reduced_motion:
		return
	node.offset_transform_enabled = true
	var loop: Tween = node.create_tween().set_loops()
	(
		loop
		. tween_property(node, "offset_transform_rotation", TAU * signf(seconds), absf(seconds))
		. from(0.0)
	)


static func pulse(node: CanvasItem, low: float, high: float, time: float = 0.0) -> void:
	if not Settings.reduced_motion:
		Feel.loop(node, "modulate:a", low, high, time if time > 0.0 else Tokens.t("pulse"))
