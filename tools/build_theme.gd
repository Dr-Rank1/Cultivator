extends SceneTree

## Writes res://ui/theme/ninefold.tres from the kit frames and data/tuning/ui.json.
## Run: godot --headless --path . -s res://tools/build_theme.gd

const OUT: String = "res://ui/theme/ninefold.tres"
const LABELS: Dictionary = {
	"LabelCeremony": ["ceremony", "gold", true],
	"LabelTitle": ["title", "gold", true],
	"LabelHeading": ["heading", "text-light", true],
	"LabelBody": ["body", "text-light", false],
	"LabelMuted": ["body", "text-muted", false],
	"LabelGold": ["body", "gold", false],
	"LabelGood": ["body", "jade", false],
	"LabelBad": ["body", "cinnabar-text", false],
	"LabelInfo": ["body", "azure-text", false],
	"LabelCaption": ["caption", "text-muted", false],
	"LabelChip": ["caption", "text-light", false],
	"LabelChipOn": ["caption", "ink-night", false],
	"LabelChipGold": ["caption", "gold", false],
	"LabelChipGood": ["caption", "jade", false],
	"LabelChipBad": ["caption", "cinnabar-text", false],
	"LabelChipInfo": ["caption", "azure-text", false],
	"LabelInk": ["body", "text-dark", false],
	"LabelInkMuted": ["caption", "text-dark-muted", false],
	"LabelInkHeading": ["heading", "text-dark", true],
	"LabelInkGood": ["body", "jade-ink", false],
	"LabelInkBad": ["body", "cinnabar-deep", false],
}
const PANELS: Dictionary = {
	"PanelLacquer": ["panel_lacquer", 40, 40, 32, 28],
	"RowCard": ["panel_plain", 40, 40, 24, 16],
	"RowCardOn": ["btn_selected", 28, 28, 24, 16],
	"PanelScroll": ["panel_scroll", 40, 36, 64, 48],
	"ToastCard": ["panel_toast", 40, 40, 32, 16],
	"Chip": ["chip", 28, 27, 20, 8],
	"ChipOn": ["chip_on", 28, 27, 20, 8],
	"ChipGold": ["chip_gold", 28, 27, 20, 8],
	"ChipRed": ["chip_red", 28, 27, 20, 8],
	"ChipJade": ["chip_jade", 28, 27, 20, 8],
	"ChipAzure": ["chip_azure", 28, 27, 20, 8],
	"Badge": ["badge", 20, 19, 12, 0],
	"TabStrip": ["tabbar", 8, 8, 0, 8],
}
const BUTTONS: Dictionary = {
	"ButtonPrimary": ["btn_primary", "btn_primary_down", "btn_primary_off", 44, "text-dark"],
	"ButtonSecondary": ["btn_secondary", "btn_secondary_down", "btn_secondary_off", 28, ""],
	"ButtonSelected": ["btn_selected", "btn_secondary_down", "btn_secondary_off", 28, "gold"],
	"ButtonDanger": ["btn_danger", "btn_danger_down", "btn_secondary_off", 28, ""],
	"ButtonClaim": ["btn_claim", "btn_primary_down", "btn_secondary_off", 28, "text-dark"],
}

var _theme: Theme = Theme.new()
var _tokens: Dictionary = {}
var _ui: FontVariation
var _bold: FontVariation
var _display: FontVariation


func _init() -> void:
	_tokens = JSON.parse_string(FileAccess.get_file_as_string("res://data/tuning/ui.json"))
	_ui = _font("SourceSans3-Regular", 400)
	_bold = _font("SourceSans3-Regular", 600)
	_display = _font("CormorantGaramond-SemiBold", 700)
	_theme.default_font = _ui
	_theme.default_font_size = _size("body")
	_labels()
	_buttons()
	_panels()
	_bars()
	_inputs()
	var err: int = ResourceSaver.save(_theme, OUT)
	print("theme saved: ", error_string(err))
	quit(err)


func _c(token: String, alpha: float = 1.0) -> Color:
	var color: Color = Color.html(str(_tokens["colors"][token]))
	color.a = alpha
	return color


func _size(role: String) -> int:
	return int(_tokens["type"][role])


func _font(file: String, weight: int) -> FontVariation:
	var server: TextServer = TextServerManager.get_primary_interface()
	var font: FontVariation = FontVariation.new()
	font.base_font = load("res://assets/fonts/%s.ttf" % file)
	font.variation_opentype = {server.name_to_tag("wght"): weight}
	font.opentype_features = {server.name_to_tag("tnum"): 1, server.name_to_tag("lnum"): 1}
	return font


func _tex(file: String, mx: int, my: int, cx: int, cy: int) -> StyleBoxTexture:
	var box: StyleBoxTexture = StyleBoxTexture.new()
	box.texture = load("res://assets/ui/kit/%s.png" % file)
	box.texture_margin_left = mx
	box.texture_margin_right = mx
	box.texture_margin_top = my
	box.texture_margin_bottom = my
	_pad(box, cx, cy)
	return box


func _pad(box: StyleBox, cx: int, cy: int) -> void:
	box.content_margin_left = cx
	box.content_margin_right = cx
	box.content_margin_top = cy
	box.content_margin_bottom = cy


func _flat(fill: Color, edge: Color, radius: int, width: int = 2) -> StyleBoxFlat:
	var box: StyleBoxFlat = StyleBoxFlat.new()
	box.bg_color = fill
	box.border_color = edge
	box.set_border_width_all(width)
	box.set_corner_radius_all(radius)
	_pad(box, 20, 12)
	return box


func _vary(type: String, base: String) -> void:
	_theme.set_type_variation(type, base)


func _labels() -> void:
	_theme.set_color("font_color", "Label", _c("text-light"))
	_theme.set_font_size("font_size", "Label", _size("body"))
	_theme.set_constant("line_spacing", "Label", 0)
	for type: String in LABELS:
		var row: Array = LABELS[type]
		_vary(type, "Label")
		_theme.set_font("font", type, _display if row[2] else _ui)
		_theme.set_font_size("font_size", type, _size(row[0]))
		_theme.set_color("font_color", type, _c(row[1]))
	_vary("LabelScene", "Label")
	_theme.set_font_size("font_size", "LabelScene", _size("caption"))
	_theme.set_font("font", "LabelScene", _bold)
	_theme.set_color("font_color", "LabelScene", _c("text-light"))
	_theme.set_color("font_outline_color", "LabelScene", _c("ink-night"))
	_theme.set_constant("outline_size", "LabelScene", 10)
	_vary("LabelGlyph", "Label")
	_theme.set_font("font", "LabelGlyph", load("res://assets/fonts/MaShanZheng-Subset.ttf"))
	_theme.set_font_size("font_size", "LabelGlyph", _size("ceremony"))
	_theme.set_color("font_color", "LabelGlyph", _c("text-light"))
	_theme.set_color("default_color", "RichTextLabel", _c("text-light"))
	_theme.set_font_size("normal_font_size", "RichTextLabel", _size("body"))


func _button(type: String, up: StyleBox, down: StyleBox, off: StyleBox, ink: Color) -> void:
	if type != "Button":
		_vary(type, "Button")
	_theme.set_stylebox("normal", type, up)
	_theme.set_stylebox("hover", type, up)
	_theme.set_stylebox("pressed", type, down)
	_theme.set_stylebox("hover_pressed", type, down)
	_theme.set_stylebox("disabled", type, off)
	_theme.set_stylebox("focus", type, StyleBoxEmpty.new())
	for state: String in ["font_color", "font_hover_color", "font_pressed_color"]:
		_theme.set_color(state, type, ink)
	_theme.set_color("font_focus_color", type, ink)
	_theme.set_color("font_hover_pressed_color", type, ink)
	_theme.set_color("font_disabled_color", type, _c("text-muted"))
	_theme.set_font("font", type, _bold)
	_theme.set_font_size("font_size", type, _size("action"))
	_theme.set_constant("h_separation", type, 12)
	_theme.set_constant("icon_max_width", type, 48)
	_theme.set_color("icon_normal_color", type, ink)
	_theme.set_color("icon_hover_color", type, ink)
	_theme.set_color("icon_pressed_color", type, ink)
	_theme.set_color("icon_hover_pressed_color", type, ink)
	_theme.set_color("icon_focus_color", type, ink)
	_theme.set_color("icon_disabled_color", type, _c("text-muted"))


func _buttons() -> void:
	var light: Color = _c("text-light")
	_button(
		"Button",
		_tex("btn_secondary", 28, 28, 24, 12),
		_tex("btn_secondary_down", 28, 28, 24, 12),
		_tex("btn_secondary_off", 28, 28, 24, 12),
		light
	)
	for type: String in BUTTONS:
		var row: Array = BUTTONS[type]
		var m: int = row[3]
		var cx: int = 56 if m > 40 else 24
		var ink: Color = light if row[4] == "" else _c(row[4])
		var down_m: int = 44 if row[1] == "btn_primary_down" else m
		_button(
			type,
			_tex(row[0], m, m, cx, 12),
			_tex(row[1], down_m, down_m, cx, 12),
			_tex(row[2], m, m, cx, 12),
			ink
		)
	_theme.set_font_size("font_size", "ButtonClaim", _size("body"))
	var chip: StyleBox = _tex("chip", 28, 27, 24, 8)
	var chip_on: StyleBox = _tex("chip_on", 28, 27, 24, 8)
	_button("ChipButton", chip, _tex("chip_gold", 28, 27, 24, 8), chip, light)
	_button("ChipButtonOn", chip_on, chip_on, chip, _c("ink-night"))
	for type: String in ["ChipButton", "ChipButtonOn"]:
		_theme.set_font_size("font_size", type, _size("caption"))
		_theme.set_constant("icon_max_width", type, 36)
	var none: StyleBoxEmpty = StyleBoxEmpty.new()
	for type: String in ["ButtonIcon", "TabButton", "ButtonBare"]:
		_button(type, none, none, none, light)
		_theme.set_font_size("font_size", type, _size("caption"))
	for tier: String in _tokens["rarity"] + ["empty"]:
		var slot: StyleBox = _tex("slot_" + tier, 0, 0, 0, 0)
		_button("Slot_" + tier.capitalize(), slot, slot, slot, light)
		_theme.set_font_size("font_size", "Slot_" + tier.capitalize(), _size("caption"))


func _panels() -> void:
	_theme.set_stylebox("panel", "PanelContainer", _tex("panel_plain", 40, 40, 24, 24))
	_theme.set_stylebox("panel", "Panel", _tex("panel_plain", 40, 40, 24, 24))
	for type: String in PANELS:
		var row: Array = PANELS[type]
		_vary(type, "PanelContainer")
		_theme.set_stylebox("panel", type, _tex(row[0], row[1], row[2], row[3], row[4]))
	var sheet: StyleBoxTexture = _tex("sheet", 40, 40, 32, 24)
	sheet.texture_margin_bottom = 8
	sheet.content_margin_top = 16
	sheet.content_margin_bottom = 32
	_vary("SheetPanel", "PanelContainer")
	_theme.set_stylebox("panel", "SheetPanel", sheet)
	_vary("Tooltip", "PanelContainer")
	_theme.set_stylebox("panel", "Tooltip", _flat(_c("ink-slate"), _c("gold-deep"), 16))
	_vary("ToastError", "PanelContainer")
	_theme.set_stylebox("panel", "ToastError", _flat(_c("ink-mist"), _c("cinnabar"), 16, 4))
	_vary("Scrim", "PanelContainer")
	var scrim: StyleBoxFlat = _flat(_c("ink-night", 0.9), _c("ink-night", 0.0), 16, 0)
	_pad(scrim, 16, 4)
	_theme.set_stylebox("panel", "Scrim", scrim)
	_vary("PanelClear", "PanelContainer")
	_theme.set_stylebox("panel", "PanelClear", StyleBoxEmpty.new())
	_vary("PanelPage", "PanelContainer")
	var page: StyleBoxFlat = _flat(_c("ink-night"), _c("ink-night"), 0, 0)
	_pad(page, 0, 0)
	_theme.set_stylebox("panel", "PanelPage", page)
	_theme.set_stylebox("panel", "TooltipPanel", _flat(_c("ink-slate"), _c("gold-deep"), 16))
	_theme.set_color("font_color", "TooltipLabel", _c("text-light"))
	_theme.set_font_size("font_size", "TooltipLabel", _size("caption"))
	for type: String in ["VBoxContainer", "HBoxContainer", "GridContainer", "HFlowContainer"]:
		for key: String in ["separation", "h_separation", "v_separation"]:
			_theme.set_constant(key, type, int(_tokens["size"]["gap"]))


func _bars() -> void:
	var track: StyleBox = _tex("bar_track", 16, 15, 0, 0)
	_theme.set_stylebox("background", "ProgressBar", track)
	_theme.set_stylebox("fill", "ProgressBar", _tex("bar_qi", 16, 15, 0, 0))
	_theme.set_color("font_color", "ProgressBar", _c("text-light"))
	var fills: Dictionary = {"BarQi": "bar_qi", "BarHP": "bar_hp", "BarGold": "bar_gold"}
	for type: String in fills:
		_vary(type, "ProgressBar")
		_theme.set_stylebox("background", type, track)
		_theme.set_stylebox("fill", type, _tex(fills[type], 16, 15, 0, 0))
	for type: String in ["VScrollBar", "HScrollBar"]:
		var back: StyleBoxFlat = _flat(_c("ink-mist", 0.5), _c("ink-mist", 0.0), 8, 0)
		_pad(back, 4, 4)
		var grab: StyleBoxFlat = _flat(_c("gold-deep", 0.7), _c("ink-mist", 0.0), 8, 0)
		_pad(grab, 4, 4)
		_theme.set_stylebox("scroll", type, back)
		_theme.set_stylebox("scroll_focus", type, back)
		for key: String in ["grabber", "grabber_highlight", "grabber_pressed"]:
			_theme.set_stylebox(key, type, grab)


func _inputs() -> void:
	for type: String in ["LineEdit", "TextEdit"]:
		_theme.set_stylebox("normal", type, _tex("btn_secondary", 28, 28, 24, 12))
		_theme.set_stylebox("focus", type, _tex("btn_selected", 28, 28, 24, 12))
		_theme.set_stylebox("read_only", type, _tex("btn_secondary_off", 28, 28, 24, 12))
		_theme.set_color("font_color", type, _c("text-light"))
		_theme.set_color("font_placeholder_color", type, _c("text-muted"))
		_theme.set_color("caret_color", type, _c("gold"))
		_theme.set_color("selection_color", type, _c("jade-deep", 0.6))
		_theme.set_font_size("font_size", type, _size("action"))
	_vary("Field", "LineEdit")
	_theme.set_stylebox("normal", "Field", _tex("btn_secondary", 28, 28, 24, 12))
	var slider: StyleBoxFlat = _flat(_c("ink-slate"), _c("ink-slate"), 8, 0)
	_pad(slider, 8, 8)
	var fill: StyleBoxFlat = _flat(_c("jade"), _c("jade"), 8, 0)
	_pad(fill, 8, 8)
	_theme.set_stylebox("slider", "HSlider", slider)
	_theme.set_stylebox("grabber_area", "HSlider", fill)
	_theme.set_stylebox("grabber_area_highlight", "HSlider", fill)
	var knob: Texture2D = load("res://assets/ui/kit/knob.png")
	for key: String in ["grabber", "grabber_highlight", "grabber_disabled"]:
		_theme.set_icon(key, "HSlider", knob)
	_vary("SliderGame", "HSlider")
	_theme.set_stylebox("slider", "SliderGame", slider)
