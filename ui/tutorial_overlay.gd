extends PanelContainer

## One-idea tutorial banner, then one-shot hints.

var _label: Label
var _skip: Button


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
	if key == "":
		visible = false
		return
	_label.text = tr(key)
	visible = true


func _on_skip() -> void:
	Game.send(SimCommand.new("tutorial_skip"))
	visible = false
