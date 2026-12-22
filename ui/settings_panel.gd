extends PanelContainer

## Accessibility and feel toggles.

signal closed

var _box: VBoxContainer


func _ready() -> void:
	visible = false
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var pad: MarginContainer = MarginContainer.new()
	pad.add_theme_constant_override("margin_left", 48)
	pad.add_theme_constant_override("margin_right", 48)
	pad.add_theme_constant_override("margin_top", 160)
	pad.add_theme_constant_override("margin_bottom", 160)
	add_child(pad)
	_box = VBoxContainer.new()
	_box.add_theme_constant_override("separation", 12)
	pad.add_child(_box)
	_box.add_child(InkTheme.label(tr("ui.settings"), 48, InkTheme.INK, true))
	_add_toggle("ui.timing_assist", "timing_assist")
	_add_toggle("ui.auto_guard", "auto_guard")
	_add_toggle("ui.reduced_motion", "reduced_motion")
	_add_toggle("ui.haptics_off", "haptics_off")
	_add_toggle("ui.large_text", "large_text")
	var close: Button = InkTheme.button(tr("ui.offline_ok"))
	close.pressed.connect(_on_close)
	_box.add_child(close)


func open() -> void:
	visible = true
	_refresh_labels()


func _add_toggle(key: String, field: String) -> void:
	var button: Button = InkTheme.button("")
	button.set_meta("key", key)
	button.set_meta("field", field)
	button.pressed.connect(_on_toggle.bind(button))
	_box.add_child(button)


func _refresh_labels() -> void:
	for child: Node in _box.get_children():
		if not (child is Button) or not child.has_meta("field"):
			continue
		var button: Button = child as Button
		var field: String = str(button.get_meta("field"))
		var on: bool = bool(Settings.get(field))
		button.text = "%s: %s" % [tr(str(button.get_meta("key"))), tr("ui.on" if on else "ui.off")]


func _on_toggle(button: Button) -> void:
	var field: String = str(button.get_meta("field"))
	Settings.set(field, not bool(Settings.get(field)))
	Settings.save_to_disk()
	_refresh_labels()


func _on_close() -> void:
	visible = false
	closed.emit()
