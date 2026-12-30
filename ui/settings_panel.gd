extends PanelContainer

## Accessibility, audio, save export, and credits.

signal closed

const LICENSES: Array[String] = [
	"res://assets/fonts/OFL-SourceSans3.txt",
	"res://assets/fonts/OFL-CormorantGaramond.txt",
	"res://addons/dialogue_manager/LICENSE",
]

var _box: VBoxContainer
var _credits: Label
var _delete_armed: bool = false
var _status: Label


func _ready() -> void:
	visible = false
	z_index = 8
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var pad: MarginContainer = MarginContainer.new()
	pad.add_theme_constant_override("margin_left", 48)
	pad.add_theme_constant_override("margin_right", 48)
	pad.add_theme_constant_override("margin_top", 48)
	pad.add_theme_constant_override("margin_bottom", 48)
	add_child(pad)
	var outer: VBoxContainer = VBoxContainer.new()
	outer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	outer.add_theme_constant_override("separation", 12)
	pad.add_child(outer)
	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	outer.add_child(scroll)
	_box = VBoxContainer.new()
	_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_box.add_theme_constant_override("separation", 12)
	scroll.add_child(_box)
	_box.add_child(InkTheme.label(tr("ui.settings"), 48, InkTheme.INK, true))
	_add_toggle("ui.timing_assist", "timing_assist")
	_add_toggle("ui.auto_guard", "auto_guard")
	_add_toggle("ui.reduced_motion", "reduced_motion")
	_add_toggle("ui.haptics_off", "haptics_off")
	_add_toggle("ui.large_text", "large_text")
	_add_toggle("ui.fx_high", "fx_high")
	_box.add_child(
		InkTheme.label("%s: %s" % [tr("ui.language"), tr("ui.english")], 32, InkTheme.INK)
	)
	_add_volume("ui.master_volume", "master_volume")
	_add_volume("ui.music_volume", "music_volume")
	_add_volume("ui.sfx_volume", "sfx_volume")
	_add_action("ui.export_save", _on_export)
	_add_action("ui.import_save", _on_import)
	_add_action("ui.delete_save", _on_delete)
	_add_action("ui.credits", _on_credits)
	_add_action("ui.copy_diagnostics", _on_diagnostics)
	_status = InkTheme.label("", 32, InkTheme.INK_SOFT)
	_box.add_child(_status)
	_credits = InkTheme.label("", 28, InkTheme.INK_SOFT)
	_credits.visible = false
	_box.add_child(_credits)
	var close: Button = InkTheme.button(tr("ui.offline_ok"))
	close.pressed.connect(_on_close)
	outer.add_child(close)


func open() -> void:
	visible = true
	_delete_armed = false
	_refresh_labels()


func _add_toggle(key: String, field: String) -> void:
	var button: Button = InkTheme.button("")
	button.set_meta("key", key)
	button.set_meta("field", field)
	button.pressed.connect(_on_toggle.bind(button))
	_box.add_child(button)


func _add_volume(key: String, field: String) -> void:
	_box.add_child(InkTheme.label(tr(key), 32, InkTheme.INK_SOFT))
	var slider: HSlider = HSlider.new()
	slider.min_value = 0.0
	slider.max_value = 1.0
	slider.step = 0.05
	slider.custom_minimum_size = Vector2(0, 96)
	slider.set_meta("field", field)
	slider.value_changed.connect(_on_volume.bind(field))
	_box.add_child(slider)


func _add_action(key: String, handler: Callable) -> void:
	var button: Button = InkTheme.button(tr(key))
	button.pressed.connect(handler)
	_box.add_child(button)


func _refresh_labels() -> void:
	for child: Node in _box.get_children():
		if child is Button and child.has_meta("field"):
			var button: Button = child as Button
			var field: String = str(button.get_meta("field"))
			var on: bool = bool(Settings.get(field))
			button.text = (
				"%s: %s"
				% [
					tr(str(button.get_meta("key"))),
					tr("ui.on" if on else "ui.off"),
				]
			)
		elif child is HSlider:
			var slider: HSlider = child as HSlider
			slider.value = float(Settings.get(str(slider.get_meta("field"))))


func _on_toggle(button: Button) -> void:
	var field: String = str(button.get_meta("field"))
	Settings.set(field, not bool(Settings.get(field)))
	Settings.save_to_disk()
	_refresh_labels()
	if field == "large_text" or field == "fx_high" or field == "reduced_motion":
		ShellChrome.refresh_fonts(get_tree().root)


func _on_volume(value: float, field: String) -> void:
	Settings.set(field, value)
	Settings.save_to_disk()
	Audio.refresh_volumes()


func _on_export() -> void:
	DisplayServer.clipboard_set(Save.export_text())
	_status.text = tr("ui.export_ok")


func _on_import() -> void:
	var ok: bool = GameSession.import_save(DisplayServer.clipboard_get())
	_status.text = tr("ui.import_ok" if ok else "ui.import_bad")


func _on_delete() -> void:
	if not _delete_armed:
		_delete_armed = true
		_status.text = tr("ui.delete_again")
		return
	Save.delete_save()
	GameSession.begin_fresh()
	_delete_armed = false
	_status.text = tr("ui.delete_save")


func _on_diagnostics() -> void:
	DisplayServer.clipboard_set(ShellChrome.diagnostics_text())
	_status.text = tr("ui.diagnostics_ok")


func _on_credits() -> void:
	_credits.visible = not _credits.visible
	if not _credits.visible:
		return
	var file: FileAccess = FileAccess.open("res://CREDITS.md", FileAccess.READ)
	_credits.text = (CreditsText.plain(file.get_as_text()) if file != null else tr("ui.credits"))
	for path: String in LICENSES:
		if FileAccess.file_exists(path):
			_credits.text += "\n\n" + FileAccess.get_file_as_string(path)
	_credits.text += "\n\n" + Engine.get_license_text()


func _on_close() -> void:
	visible = false
	closed.emit()
