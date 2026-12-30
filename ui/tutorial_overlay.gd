extends PanelContainer

## One-idea tutorial banner, then one-shot hints.

var _label: Label
var _skip: Button
var _hint_key: String = ""


func _ready() -> void:
	visible = false
	z_index = 6
	set_anchors_preset(Control.PRESET_TOP_WIDE)
	offset_top = 24
	offset_bottom = 220
	offset_left = 24
	offset_right = -24
	mouse_filter = Control.MOUSE_FILTER_STOP
	var box: VBoxContainer = VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	add_child(box)
	_label = InkTheme.label("", 32, InkTheme.INK)
	box.add_child(_label)
	_skip = InkTheme.button(tr("ui.tutorial_skip"))
	_skip.pressed.connect(_on_skip)
	box.add_child(_skip)


func refresh() -> void:
	if Game.sim == null or not Game.sim.state.life_started:
		visible = false
		return
	var state: GameState = Game.sim.state
	if state.qi > 0.0 and state.tutorial_step == 0 and not state.tutorial_done:
		Game.send(SimCommand.new("tutorial_advance", {"step_id": "meditate"}))
	var key: String = TutorialFlow.current_key(state, Game.content)
	if key == "" and (get_parent().get("_margin") as Control).visible:
		key = _take_hint(state)
	if key == "":
		visible = false
		return
	_label.text = tr(key)
	_skip.text = tr("ui.hint_ok" if _hint_key != "" else "ui.tutorial_skip")
	visible = true


func _take_hint(state: GameState) -> String:
	if _hint_key == "" and Game.combat == null and Game.tribulation == null:
		var hint_id: String = TutorialFlow.due_hint(state, Game.content)
		if hint_id != "":
			var result: SimResult = Game.send(SimCommand.new("hint_take", {"hint_id": hint_id}))
			_hint_key = str(result.data.get("text_key", ""))
	return _hint_key


func _on_skip() -> void:
	if _hint_key != "":
		_hint_key = ""
	else:
		Game.send(SimCommand.new("tutorial_skip"))
	visible = false
