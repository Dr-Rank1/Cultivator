class_name SheetHost
extends Control

## Stack of bottom sheets. Drag down, tap outside, or Back closes the top one.

signal changed

static var main: SheetHost

var _stack: Array[Dictionary] = []
var _drag: float = 0.0


func _ready() -> void:
	Kit.fill(self)
	z_index = 10
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	main = self


func _exit_tree() -> void:
	if main == self:
		main = null


## Opens a sheet and returns its body. Put pinned actions in `actions()`.
func open(title: String, tag: String = "") -> VBoxContainer:
	var layer: Control = Control.new()
	Kit.fill(layer)
	add_child(layer)
	var veil: ColorRect = ColorRect.new()
	veil.color = Tokens.c("ink-night", Tokens.px("scrim"))
	Kit.fill(veil)
	veil.gui_input.connect(_on_veil)
	layer.add_child(veil)
	var sheet: PanelContainer = Kit.panel("SheetPanel")
	sheet.mouse_filter = Control.MOUSE_FILTER_STOP
	sheet.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	sheet.grow_vertical = Control.GROW_DIRECTION_BEGIN
	layer.add_child(sheet)
	var handle: Control = Control.new()
	handle.custom_minimum_size.y = 32
	handle.mouse_filter = Control.MOUSE_FILTER_STOP
	handle.draw.connect(
		func() -> void:
			handle.draw_rect(
				Rect2(handle.size.x * 0.5 - 60, 8, 120, 10), Tokens.c("text-muted", 0.5)
			)
	)
	handle.gui_input.connect(_on_drag.bind(sheet))
	var heading: Label = Kit.label(title, "LabelHeading")
	var shut: FeelButton = FeelButton.round_icon("close", tr("ui.close"), close, 96, false)
	shut.cue = ""
	shut.mark.self_modulate = Tokens.c("text-muted")
	var head: HBoxContainer = Kit.row([heading, shut])
	head.gui_input.connect(_on_drag.bind(sheet))
	var body: VBoxContainer = Kit.col()
	var scroller: ScrollContainer = Kit.scroll(body)
	var actions: VBoxContainer = Kit.col()
	var frame: VBoxContainer = Kit.col([handle, head, scroller, Kit.spacer(8), actions], 16)
	sheet.add_child(frame)
	_stack.append({"layer": layer, "body": body, "actions": actions, "tag": tag, "head": heading})
	body.minimum_size_changed.connect(_fit.bind(scroller, body, frame))
	actions.minimum_size_changed.connect(_fit.bind(scroller, body, frame))
	_fit.call_deferred(scroller, body, frame)
	Feel.cue("sheet_open")
	Feel.pop_in(sheet)
	changed.emit()
	return body


func actions() -> VBoxContainer:
	return _stack.back()["actions"] if not _stack.is_empty() else null


func body() -> VBoxContainer:
	return _stack.back()["body"] if not _stack.is_empty() else null


func top_tag() -> String:
	return _stack.back()["tag"] if not _stack.is_empty() else ""


func is_open() -> bool:
	return not _stack.is_empty()


func close() -> void:
	if _stack.is_empty():
		return
	var top: Dictionary = _stack.pop_back()
	var layer: Control = top["layer"]
	Feel.cue("sheet_close")
	(layer.get_child(0) as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
	Feel.pop_out(layer, layer.queue_free)
	changed.emit()


func close_all() -> void:
	for entry: Dictionary in _stack:
		(entry["layer"] as Control).queue_free()
	_stack.clear()
	changed.emit()


func confirm(
	title: String, text: String, yes: String, on_yes: Callable, danger: bool = true
) -> void:
	var content: VBoxContainer = open(title, "confirm")
	content.add_child(Kit.label(text, "LabelMuted"))
	var go: FeelButton = Kit.button(
		yes,
		func() -> void:
			close()
			on_yes.call(),
		"ButtonDanger" if danger else "ButtonPrimary"
	)
	var stay: FeelButton = Kit.button(tr("ui.cancel"), close)
	stay.cue = ""
	go.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stay.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	actions().add_child(Kit.row([stay, go]))


func _fit(scroller: ScrollContainer, content: Control, frame: Control) -> void:
	if not is_instance_valid(scroller) or not scroller.is_inside_tree():
		return
	var other: float = frame.get_combined_minimum_size().y - scroller.custom_minimum_size.y + 48
	var room: float = size.y * Tokens.px("sheet_max") - other
	var want: float = minf(content.get_combined_minimum_size().y, maxf(room, 200))
	if not is_equal_approx(want, scroller.custom_minimum_size.y):
		scroller.custom_minimum_size.y = want
		var sheet: Control = frame.get_parent()
		sheet.offset_top = 0
		sheet.offset_bottom = 0


func _on_veil(event: InputEvent) -> void:
	var tap: InputEventMouseButton = event as InputEventMouseButton
	if tap != null and tap.pressed and tap.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		close()


func _on_drag(event: InputEvent, sheet: Control) -> void:
	if event is InputEventMouseButton:
		if (event as InputEventMouseButton).pressed:
			_drag = 0.0
		elif _drag > Tokens.px("sheet_drag"):
			_drag = 0.0
			close()
		else:
			sheet.offset_transform_position.y = 0
	elif event is InputEventMouseMotion:
		_drag = maxf(_drag + (event as InputEventMouseMotion).relative.y, 0.0)
		sheet.offset_transform_enabled = true
		sheet.offset_transform_position.y = _drag
