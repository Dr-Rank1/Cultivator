class_name InkTheme
extends RefCounted

## Paper and ink theme from the art bible.

const PAPER: Color = Color(0.953, 0.929, 0.886, 1.0)
const PAPER_SHADOW: Color = Color(0.894, 0.847, 0.769, 1.0)
const INK: Color = Color(0.110, 0.102, 0.090, 1.0)
const INK_SOFT: Color = Color(0.290, 0.271, 0.235, 1.0)
const JADE: Color = Color(0.220, 0.431, 0.345, 1.0)
const CINNABAR: Color = Color(0.698, 0.227, 0.184, 1.0)
const GOLD: Color = Color(0.769, 0.631, 0.353, 1.0)
const NIGHT: Color = Color(0.141, 0.188, 0.220, 1.0)
const MIST: Color = Color(0.788, 0.816, 0.784, 1.0)
const WOOD: Color = Color(0.239, 0.478, 0.290, 1.0)
const FIRE: Color = Color(0.769, 0.271, 0.176, 1.0)
const EARTH: Color = Color(0.690, 0.537, 0.282, 1.0)
const METAL: Color = Color(0.753, 0.776, 0.808, 1.0)
const WATER: Color = Color(0.227, 0.435, 0.561, 1.0)

static var _ui_font: Font
static var _display_font: Font


static func ui_font() -> Font:
	if _ui_font == null and ResourceLoader.exists("res://assets/fonts/SourceSans3-Regular.ttf"):
		_ui_font = _weighted("res://assets/fonts/SourceSans3-Regular.ttf", 400)
	return _ui_font


## Both bundled fonts are variable and default to their lightest weight.
static func _weighted(path: String, weight: int) -> Font:
	var font: FontVariation = FontVariation.new()
	font.base_font = load(path) as Font
	font.variation_opentype = {
		TextServerManager.get_primary_interface().name_to_tag("wght"): weight
	}
	return font


static func display_font() -> Font:
	if (
		_display_font == null
		and ResourceLoader.exists("res://assets/fonts/CormorantGaramond-SemiBold.ttf")
	):
		_display_font = _weighted("res://assets/fonts/CormorantGaramond-SemiBold.ttf", 600)
	return _display_font


static func make_theme() -> Theme:
	var theme: Theme = Theme.new()
	var ui: Font = ui_font()
	var display: Font = display_font()
	if ui != null:
		theme.default_font = ui
	theme.default_font_size = 32
	theme.set_color("font_color", "Label", INK)
	theme.set_color("font_color", "Button", PAPER)
	theme.set_color("font_disabled_color", "Button", INK_SOFT)
	theme.set_font_size("font_size", "Button", 36)
	theme.set_font_size("font_size", "Label", 32)
	if display != null:
		theme.set_font("font", "Label", ui if ui != null else display)
	theme.set_stylebox("normal", "Button", _button_box(INK))
	theme.set_stylebox("hover", "Button", _button_box(INK))
	theme.set_stylebox("pressed", "Button", _button_box(CINNABAR))
	theme.set_stylebox("disabled", "Button", _button_box(PAPER_SHADOW))
	theme.set_stylebox("focus", "Button", _button_box(INK))
	theme.set_stylebox("panel", "PanelContainer", _panel_box())
	theme.set_stylebox("background", "ProgressBar", _bar_box(PAPER_SHADOW))
	theme.set_stylebox("fill", "ProgressBar", _bar_box(JADE))
	theme.set_color("font_color", "LineEdit", INK)
	theme.set_color("font_placeholder_color", "LineEdit", INK_SOFT)
	theme.set_color("caret_color", "LineEdit", INK)
	theme.set_color("selection_color", "LineEdit", Color(JADE.r, JADE.g, JADE.b, 0.35))
	theme.set_font_size("font_size", "LineEdit", 36)
	theme.set_stylebox("normal", "LineEdit", _line_box())
	theme.set_stylebox("focus", "LineEdit", _line_box())
	return theme


static func label(text: String, size: int, color: Color, display: bool = false) -> Label:
	var node: Label = Label.new()
	node.text = text
	node.accessibility_name = text
	node.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	node.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	node.set_meta("base_font", size)
	node.add_theme_font_size_override("font_size", Settings.font_size(size))
	node.add_theme_color_override("font_color", color)
	if color.get_luminance() < 0.5:
		node.add_theme_color_override("font_outline_color", Color(PAPER, 0.85))
		node.add_theme_constant_override("outline_size", 8)
	var font: Font = display_font() if display else ui_font()
	if font != null:
		node.add_theme_font_override("font", font)
	return node


## Keeps ink text readable over dark or busy art.
static func back_with_paper(node: Label) -> void:
	var box: StyleBoxFlat = StyleBoxFlat.new()
	box.bg_color = Color(PAPER, 0.88)
	box.set_corner_radius_all(16)
	box.set_content_margin_all(6)
	box.content_margin_left = 20
	box.content_margin_right = 20
	node.add_theme_stylebox_override("normal", box)


static func element_color(element: String) -> Color:
	match element:
		"wood":
			return WOOD
		"fire":
			return FIRE
		"earth":
			return EARTH
		"metal":
			return METAL
		"water":
			return WATER
		_:
			return INK


static func element_glyph(element: String) -> String:
	match element:
		"wood":
			return "▲"
		"fire":
			return "△"
		"earth":
			return "■"
		"metal":
			return "◆"
		"water":
			return "●"
		_:
			return "○"


static func pips(stacks: int) -> String:
	var text: String = ""
	for i: int in 4:
		text += "●" if i < stacks else "○"
	return text


static func bar(fill: Color) -> ProgressBar:
	var node: ProgressBar = ProgressBar.new()
	node.custom_minimum_size = Vector2(0, 28)
	node.show_percentage = false
	node.max_value = 1.0
	var fill_box: StyleBoxFlat = StyleBoxFlat.new()
	fill_box.bg_color = fill
	node.add_theme_stylebox_override("fill", fill_box)
	return node


static func button(text: String) -> Button:
	var node: Button = Button.new()
	node.text = text
	node.accessibility_name = text
	node.custom_minimum_size = Vector2(0, 96)
	node.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	node.set_meta("base_font", 36)
	node.add_theme_font_size_override("font_size", Settings.font_size(36))
	node.pressed.connect(func() -> void: Audio.play_ui("click"))
	return node


static func night_button(text: String) -> Button:
	var node: Button = button(text)
	var idle: StyleBoxFlat = _button_box(PAPER)
	var pressed: StyleBoxFlat = _button_box(GOLD)
	var disabled: StyleBoxFlat = _button_box(Color(MIST, 0.8))
	node.add_theme_stylebox_override("normal", idle)
	node.add_theme_stylebox_override("hover", idle)
	node.add_theme_stylebox_override("pressed", pressed)
	node.add_theme_stylebox_override("disabled", disabled)
	node.add_theme_stylebox_override("focus", idle)
	node.add_theme_color_override("font_color", INK)
	node.add_theme_color_override("font_hover_color", INK)
	node.add_theme_color_override("font_pressed_color", INK)
	node.add_theme_color_override("font_disabled_color", INK_SOFT)
	return node


static func cooldown_sweep(host: Button) -> ProgressBar:
	var sweep: ProgressBar = bar(GOLD)
	sweep.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sweep.show_percentage = false
	sweep.max_value = 1.0
	sweep.visible = false
	var empty: StyleBoxFlat = StyleBoxFlat.new()
	empty.bg_color = Color(0, 0, 0, 0)
	sweep.add_theme_stylebox_override("background", empty)
	sweep.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	sweep.offset_left = 12.0
	sweep.offset_right = -12.0
	sweep.offset_top = -16.0
	sweep.offset_bottom = -8.0
	host.add_child(sweep)
	return sweep


static func _button_box(fill: Color) -> StyleBoxFlat:
	var box: StyleBoxFlat = StyleBoxFlat.new()
	box.bg_color = fill
	box.corner_radius_top_left = 18
	box.corner_radius_top_right = 18
	box.corner_radius_bottom_left = 18
	box.corner_radius_bottom_right = 18
	box.content_margin_left = 16
	box.content_margin_right = 16
	box.content_margin_top = 12
	box.content_margin_bottom = 12
	return box


static func _panel_box() -> StyleBox:
	if ResourceLoader.exists("res://assets/ui/panel_frame.png"):
		var framed: StyleBoxTexture = StyleBoxTexture.new()
		framed.texture = load("res://assets/ui/panel_frame.png") as Texture2D
		framed.texture_margin_left = 36.0
		framed.texture_margin_right = 36.0
		framed.texture_margin_top = 36.0
		framed.texture_margin_bottom = 36.0
		framed.content_margin_left = 32.0
		framed.content_margin_right = 32.0
		framed.content_margin_top = 28.0
		framed.content_margin_bottom = 32.0
		return framed
	var box: StyleBoxFlat = StyleBoxFlat.new()
	box.bg_color = PAPER
	box.border_color = Color(INK.r, INK.g, INK.b, 0.4)
	box.border_width_left = 2
	box.border_width_right = 2
	box.border_width_top = 2
	box.border_width_bottom = 2
	box.corner_radius_top_left = 20
	box.corner_radius_top_right = 20
	box.corner_radius_bottom_left = 20
	box.corner_radius_bottom_right = 20
	box.content_margin_left = 24
	box.content_margin_right = 24
	box.content_margin_top = 20
	box.content_margin_bottom = 20
	return box


static func sync_access(root: Node) -> void:
	if root is Label:
		(root as Label).accessibility_name = (root as Label).text
	elif root is Button:
		(root as Button).accessibility_name = (root as Button).text
	elif root is LineEdit:
		var field: LineEdit = root as LineEdit
		field.accessibility_name = field.text if field.text != "" else field.placeholder_text
	elif root is RichTextLabel:
		(root as RichTextLabel).accessibility_name = (root as RichTextLabel).get_parsed_text()
	for i: int in root.get_child_count():
		sync_access(root.get_child(i))


static func _line_box() -> StyleBoxFlat:
	var box: StyleBoxFlat = StyleBoxFlat.new()
	box.bg_color = PAPER_SHADOW
	box.border_color = Color(INK.r, INK.g, INK.b, 0.4)
	box.set_border_width_all(2)
	box.set_corner_radius_all(16)
	box.content_margin_left = 16
	box.content_margin_right = 16
	box.content_margin_top = 12
	box.content_margin_bottom = 12
	return box


static func _bar_box(fill: Color) -> StyleBoxFlat:
	var box: StyleBoxFlat = StyleBoxFlat.new()
	box.bg_color = fill
	box.corner_radius_top_left = 8
	box.corner_radius_top_right = 8
	box.corner_radius_bottom_left = 8
	box.corner_radius_bottom_right = 8
	return box
