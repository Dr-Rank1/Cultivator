extends PanelContainer

## Art-bible dialogue balloon: portrait, speaker, typewriter, large choices.

signal finished(event_id: String)
signal fight_requested(enemy_id: String)

var _host: DialogueHost
var _portrait: TextureRect
var _speaker: Label
var _body: Label
var _choices: VBoxContainer
var _continue: Button
var _skip: Button
var _full_text: String = ""
var _shown: int = 0
var _event_id: String = ""
var _resource: Resource
var _line: Variant
var _waiting_choice: bool = false


func _ready() -> void:
	visible = false
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_host = DialogueHost.new()
	add_child(_host)
	var pad: MarginContainer = MarginContainer.new()
	pad.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	pad.add_theme_constant_override("margin_left", 36)
	pad.add_theme_constant_override("margin_right", 36)
	pad.add_theme_constant_override("margin_top", 80)
	pad.add_theme_constant_override("margin_bottom", 48)
	add_child(pad)
	var box: VBoxContainer = VBoxContainer.new()
	box.add_theme_constant_override("separation", 16)
	pad.add_child(box)
	_portrait = TextureRect.new()
	_portrait.custom_minimum_size = Vector2(160, 160)
	_portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_portrait.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	box.add_child(_portrait)
	_speaker = InkTheme.label("", 40, InkTheme.INK, true)
	box.add_child(_speaker)
	_body = InkTheme.label("", 36, InkTheme.INK)
	_body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_child(_body)
	_choices = VBoxContainer.new()
	_choices.add_theme_constant_override("separation", 12)
	box.add_child(_choices)
	_continue = InkTheme.button(tr("ui.dialogue_continue"))
	_continue.pressed.connect(_on_continue)
	box.add_child(_continue)
	_skip = InkTheme.button(tr("ui.dialogue_skip"))
	_skip.pressed.connect(_skip_type)
	box.add_child(_skip)


func open_event(event_id: String, path: String) -> void:
	_event_id = event_id
	_host.bind(Game.sim.state, Game.content)
	_resource = load(path)
	if _resource == null and FileAccess.file_exists(path):
		var file: FileAccess = FileAccess.open(path, FileAccess.READ)
		if file != null:
			_resource = _host.manager.call("create_resource_from_text", file.get_as_text())
	visible = true
	_advance("start")


func _process(delta: float) -> void:
	if not visible or _shown >= _full_text.length():
		return
	_shown = mini(_full_text.length(), _shown + int(ceil(delta * 42.0)))
	_body.text = _full_text.substr(0, _shown)


func _advance(key: String) -> void:
	_line = await _host.next_line(_resource, key)
	if _line == null:
		_close()
		return
	_show_line(_line)


func _show_line(line: Variant) -> void:
	var speaker_id: String = str(line.get("character")).to_lower()
	_speaker.text = tr("speaker.%s" % speaker_id) if speaker_id != "" else tr("speaker.narrator")
	_portrait.texture = ArtCatalog.speaker_portrait(speaker_id)
	var static_id: String = str(line.get("static_id"))
	_full_text = tr(static_id) if static_id != "" else str(line.get("text"))
	_shown = 0
	_body.text = ""
	_clear_choices()
	var responses: Array = line.get("responses")
	_waiting_choice = false
	for response_raw: Variant in responses:
		if response_raw == null:
			continue
		if not bool(response_raw.get("is_allowed")):
			continue
		_waiting_choice = true
		var button: Button = InkTheme.button(_response_text(response_raw))
		button.pressed.connect(_on_choice.bind(str(response_raw.get("next_id"))))
		_choices.add_child(button)
	_continue.visible = not _waiting_choice
	_skip.visible = true


func _response_text(response: Variant) -> String:
	var static_id: String = str(response.get("static_id"))
	if static_id != "":
		return tr(static_id)
	return str(response.get("text"))


func _on_choice(next_id: String) -> void:
	if _shown < _full_text.length():
		_skip_type()
		return
	_advance(next_id)


func _on_continue() -> void:
	if _shown < _full_text.length():
		_skip_type()
		return
	if _line == null:
		_close()
		return
	_advance(str(_line.get("next_id")))


func _skip_type() -> void:
	_shown = _full_text.length()
	_body.text = _full_text


func _clear_choices() -> void:
	for child: Node in _choices.get_children():
		child.queue_free()


func _close() -> void:
	visible = false
	var fight: String = ""
	if _host.api != null:
		fight = _host.api.pending_fight
	finished.emit(_event_id)
	if fight != "":
		fight_requested.emit(fight)
