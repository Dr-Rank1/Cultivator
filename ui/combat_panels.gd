extends RefCounted

## Pause and result overlays for the duel screen.

var pause: PanelContainer
var result: PanelContainer
var result_body: Label


func build(host: Control, on_resume: Callable, on_close: Callable) -> void:
	pause = _overlay(host, tr("ui.paused"), tr("ui.resume"), on_resume)
	result = _overlay(host, tr("ui.fight_over"), tr("ui.back"), on_close)
	result_body = result.get_node("Pad/Box/Body") as Label


func show_result(state: CombatState) -> void:
	if result.visible:
		return
	var title: String = tr("ui.victory" if state.outcome == "victory" else "ui.defeat")
	if state.outcome == "fled":
		title = tr("ui.fled")
	result_body.text = title
	if state.outcome == "victory" and state.loot_item != "":
		result_body.text = (
			"%s\n%s %s"
			% [title, tr("item.%s" % state.loot_item), NumberFormat.format(state.loot_amount)]
		)
	result.visible = true


func hide_all() -> void:
	pause.visible = false
	result.visible = false


func _overlay(host: Control, title: String, action: String, handler: Callable) -> PanelContainer:
	var panel: PanelContainer = PanelContainer.new()
	panel.visible = false
	panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	host.add_child(panel)
	var pad: MarginContainer = MarginContainer.new()
	pad.name = "Pad"
	pad.add_theme_constant_override("margin_left", 48)
	pad.add_theme_constant_override("margin_right", 48)
	pad.add_theme_constant_override("margin_top", 280)
	pad.add_theme_constant_override("margin_bottom", 280)
	panel.add_child(pad)
	var box: VBoxContainer = VBoxContainer.new()
	box.name = "Box"
	box.add_theme_constant_override("separation", 16)
	pad.add_child(box)
	box.add_child(InkTheme.label(title, 44, InkTheme.INK, true))
	var body: Label = InkTheme.label("", 32, InkTheme.INK)
	body.name = "Body"
	box.add_child(body)
	var button: Button = InkTheme.button(action)
	button.pressed.connect(handler)
	box.add_child(button)
	return panel
