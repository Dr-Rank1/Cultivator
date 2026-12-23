extends PanelContainer

## Short result toast after a node or event.

var _label: Label
var _left: float = 0.0


func _ready() -> void:
	visible = false
	set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	offset_top = -300
	offset_bottom = -200
	offset_left = 36
	offset_right = -36
	_label = InkTheme.label("", 32, InkTheme.INK)
	add_child(_label)


func show_text(text: String) -> void:
	_label.text = text
	visible = true
	_left = 2.4
	InkFx.stamp(self)


func _process(delta: float) -> void:
	if not visible:
		return
	_left -= delta
	if _left <= 0.0:
		visible = false
