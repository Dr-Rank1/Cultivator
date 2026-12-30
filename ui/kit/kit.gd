# gdlint: disable=max-public-methods
class_name Kit
extends RefCounted

## Builders for every control in the game. Screens never make raw controls.

static var _cache: Dictionary = {}
static var _theme: Theme


static func theme() -> Theme:
	if _theme == null:
		_theme = load("res://ui/theme/ninefold.tres") as Theme
	return _theme


static func tex(file: String) -> Texture2D:
	return _load("res://assets/ui/kit/%s.png" % file)


static func icon(file: String) -> Texture2D:
	var found: Texture2D = _load("res://assets/ui/icons/%s.svg" % file)
	return found if found != null else _load("res://assets/ui/icons/sparkle.svg")


static func art(file: String) -> Texture2D:
	return _load("res://assets/ui/scene/%s.png" % file)


static func num(value: float) -> String:
	return NumberFormat.format(value, Settings.chinese_units)


static func tr_f(key: String, args: Variant = null) -> String:
	var text: String = TranslationServer.translate(key)
	return text if args == null else text % args


## A label in one of the theme's text roles. Wraps unless `wrap` is false.
static func label(
	text: String, role: String = "LabelBody", center: bool = false, wrap: bool = true
) -> Label:
	var node: Label = Label.new()
	node.theme_type_variation = role
	node.text = text
	node.accessibility_name = text
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	node.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	if center:
		node.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if wrap:
		node.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		node.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scale_font(node, role)
	return node


static func line(text: String, role: String = "LabelChip") -> Label:
	return label(text, role, true, false)


static func scale_font(node: Control, role: String) -> void:
	var base: int = theme().get_font_size("font_size", role)
	node.set_meta("base_font", base)
	node.add_theme_font_size_override("font_size", Settings.font_size(base))


static func button(
	text: String,
	on_press: Callable = Callable(),
	kind: String = "ButtonSecondary",
	glyph: String = ""
) -> FeelButton:
	var node: FeelButton = FeelButton.new()
	node.setup(text, kind, on_press)
	if glyph != "":
		node.icon = icon(glyph)
	return node


static func primary(text: String, on_press: Callable = Callable()) -> FeelButton:
	var node: FeelButton = button(text, on_press, "ButtonPrimary")
	node.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return node


static func panel(kind: String = "PanelLacquer", child: Control = null) -> PanelContainer:
	var node: PanelContainer = PanelContainer.new()
	node.theme_type_variation = kind
	node.mouse_filter = Control.MOUSE_FILTER_PASS
	if child != null:
		node.add_child(child)
	return node


static func col(children: Array = [], gap: int = 16) -> VBoxContainer:
	var node: VBoxContainer = VBoxContainer.new()
	node.add_theme_constant_override("separation", gap)
	node.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	node.mouse_filter = Control.MOUSE_FILTER_PASS
	for child: Control in children:
		node.add_child(child)
	return node


static func row(children: Array = [], gap: int = 16, center: bool = false) -> HBoxContainer:
	var node: HBoxContainer = HBoxContainer.new()
	node.add_theme_constant_override("separation", gap)
	node.mouse_filter = Control.MOUSE_FILTER_PASS
	if center:
		node.alignment = BoxContainer.ALIGNMENT_CENTER
	for child: Control in children:
		node.add_child(child)
	return node


static func flow(children: Array = [], gap: int = 16) -> HFlowContainer:
	var node: HFlowContainer = HFlowContainer.new()
	node.add_theme_constant_override("h_separation", gap)
	node.add_theme_constant_override("v_separation", gap)
	node.alignment = FlowContainer.ALIGNMENT_CENTER
	node.mouse_filter = Control.MOUSE_FILTER_PASS
	for child: Control in children:
		node.add_child(child)
	return node


static func grid(columns: int, gap: int = 16) -> GridContainer:
	var node: GridContainer = GridContainer.new()
	node.columns = columns
	node.add_theme_constant_override("h_separation", gap)
	node.add_theme_constant_override("v_separation", gap)
	node.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	node.mouse_filter = Control.MOUSE_FILTER_PASS
	return node


static func pad(child: Control, side: int = 32, top: int = 0, bottom: int = 0) -> MarginContainer:
	var node: MarginContainer = MarginContainer.new()
	node.add_theme_constant_override("margin_left", side)
	node.add_theme_constant_override("margin_right", side)
	node.add_theme_constant_override("margin_top", top)
	node.add_theme_constant_override("margin_bottom", bottom)
	node.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	node.mouse_filter = Control.MOUSE_FILTER_PASS
	node.add_child(child)
	return node


static func scroll(child: Control) -> ScrollContainer:
	var node: ScrollContainer = ScrollContainer.new()
	node.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	node.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	node.size_flags_vertical = Control.SIZE_EXPAND_FILL
	node.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	node.scroll_deadzone = 16
	node.add_child(child)
	return node


static func spacer(height: float = 0.0) -> Control:
	var node: Control = Control.new()
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	node.custom_minimum_size = Vector2(0, height)
	if height <= 0.0:
		node.size_flags_vertical = Control.SIZE_EXPAND_FILL
		node.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return node


static func picture(texture: Texture2D, extent: Vector2 = Vector2.ZERO) -> TextureRect:
	var node: TextureRect = TextureRect.new()
	node.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	node.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	node.texture = texture
	node.custom_minimum_size = extent
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return node


static func glyph(file: String, extent: float = 48.0, color: Color = Color.WHITE) -> TextureRect:
	var node: TextureRect = picture(icon(file), Vector2(extent, extent))
	node.self_modulate = color
	node.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	node.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	return node


static func fill(node: Control, inset: float = 0.0) -> Control:
	node.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	node.offset_left = inset
	node.offset_top = inset
	node.offset_right = -inset
	node.offset_bottom = -inset
	return node


## Pins a control to an anchor point of its parent, centered on that point plus `shift`.
static func pin(
	node: Control, anchor: Vector2, extent: Vector2, shift: Vector2 = Vector2.ZERO
) -> Control:
	node.anchor_left = anchor.x
	node.anchor_right = anchor.x
	node.anchor_top = anchor.y
	node.anchor_bottom = anchor.y
	node.offset_left = shift.x - extent.x * 0.5
	node.offset_right = shift.x + extent.x * 0.5
	node.offset_top = shift.y - extent.y * 0.5
	node.offset_bottom = shift.y + extent.y * 0.5
	return node


static func glow(color: Color) -> TextureRect:
	var node: TextureRect = picture(tex("glow"))
	node.stretch_mode = TextureRect.STRETCH_SCALE
	node.self_modulate = color
	var mat: CanvasItemMaterial = CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	node.material = mat
	return node


## Static chip. Tones: "", "On", "Gold", "Red", "Jade", "Azure".
static func chip(text: String, glyph_name: String = "", tone: String = "") -> PanelContainer:
	var roles: Dictionary = {
		"": "LabelChip",
		"On": "LabelChipOn",
		"Gold": "LabelChipGold",
		"Red": "LabelChipBad",
		"Jade": "LabelChipGood",
		"Azure": "LabelChipInfo",
	}
	var role: String = roles.get(tone, "LabelChip")
	var box: HBoxContainer = row([], 8, true)
	if glyph_name != "":
		box.add_child(glyph(glyph_name, 32, theme().get_color("font_color", role)))
	var text_node: Label = line(text, role)
	text_node.name = "Text"
	box.add_child(text_node)
	var node: PanelContainer = panel("Chip" + tone, box)
	node.custom_minimum_size.y = Tokens.px("chip")
	node.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	node.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return node


static func delta(text: String, up: bool) -> PanelContainer:
	return chip(text, "up" if up else "down", "Jade" if up else "Red")


static func filter(
	text: String, on: bool, on_press: Callable, glyph_name: String = ""
) -> FeelButton:
	var node: FeelButton = button(
		text, on_press, "ChipButtonOn" if on else "ChipButton", glyph_name
	)
	node.cue = "toggle"
	return node


static func field(hint: String) -> LineEdit:
	var node: LineEdit = LineEdit.new()
	node.theme_type_variation = "Field"
	node.placeholder_text = hint
	node.accessibility_name = hint
	node.custom_minimum_size = Vector2(Tokens.px("touch"), Tokens.px("touch"))
	node.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scale_font(node, "LineEdit")
	return node


static func slider(value: float, on_change: Callable, title: String) -> HSlider:
	var node: HSlider = HSlider.new()
	node.theme_type_variation = "SliderGame"
	node.max_value = 1.0
	node.step = 0.05
	node.value = value
	node.accessibility_name = title
	node.custom_minimum_size = Vector2(240, Tokens.px("touch"))
	node.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	node.value_changed.connect(on_change)
	node.drag_ended.connect(func(_changed: bool) -> void: Feel.cue("toggle"))
	return node


static func clear(node: Node) -> void:
	for child: Node in node.get_children():
		node.remove_child(child)
		child.queue_free()


static func _load(path: String) -> Texture2D:
	if not _cache.has(path):
		_cache[path] = load(path) as Texture2D if ResourceLoader.exists(path) else null
	return _cache[path]
