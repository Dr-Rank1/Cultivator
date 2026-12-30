extends PanelContainer

## Short result toast after a node or event.

var _label: Label
var _seal_host: Control
var _left: float = 0.0


func _ready() -> void:
	visible = false
	set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	offset_top = -300
	offset_bottom = -200
	offset_left = 36
	offset_right = -36
	grow_vertical = Control.GROW_DIRECTION_BEGIN
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_label = InkTheme.label("", 32, InkTheme.INK)
	add_child(_label)
	# Keeps the seal from stretching across the whole toast.
	_seal_host = Control.new()
	_seal_host.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_seal_host)


func show_text(text: String) -> void:
	_label.text = text
	var lines: int = text.count("\n") + 1
	var line_h: float = (
		_label.get_theme_font("font").get_height(_label.get_theme_font_size("font_size"))
		+ float(_label.get_theme_constant("line_spacing"))
	)
	var pad: float = get_theme_stylebox("panel").get_minimum_size().y
	offset_bottom = -200
	offset_top = -200 - maxf(100.0, line_h * float(lines) + pad)
	visible = true
	_left = 2.4 + 0.6 * float(lines - 1)
	InkFx.stamp(_seal_host)


func _process(delta: float) -> void:
	if not visible:
		return
	_left -= delta
	if _left <= 0.0:
		visible = false
