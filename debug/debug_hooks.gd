extends RefCounted

## Entry point for debug tools. Excluded from release exports.

const Jump: GDScript = preload("res://debug/debug_jump.gd")
const Overlay: GDScript = preload("res://debug/combat_debug.gd")
const GATES: Array[String] = ["rain", "foundation", "alchemy", "core"]


static func attach(kind: String, host: Node, target: Node) -> void:
	if kind == "cultivate":
		for gate: String in GATES:
			var button: Button = InkTheme.button(TranslationServer.translate("ui.debug_" + gate))
			button.pressed.connect(_on_gate.bind(gate, target))
			host.add_child(button)
	elif kind == "sheet" and Game.sim.state.life_started:
		for gate: String in GATES:
			host.add_child(
				Ui.button(
					TranslationServer.translate("ui.debug_" + gate), _on_sheet.bind(gate, target)
				)
			)
	elif kind == "combat":
		var overlay: PanelContainer = PanelContainer.new()
		overlay.set_script(Overlay)
		host.add_child(overlay)
		(target as Control).gui_input.connect(Callable(overlay, "on_name_tap"))


static func jump(gate: String) -> void:
	if gate == "alchemy":
		if Game.sim != null:
			Game.sim.state.alchemy_unlocked = true
		return
	Jump.call(gate, Game.sim, Game.content)


static func _on_gate(gate: String, screen: Node) -> void:
	jump(gate)
	screen.call("refresh")


static func _on_sheet(gate: String, shell: Node) -> void:
	jump(gate)
	Loadout.grant_realm(Game.sim.state, Game.content)
	Nav.close_all()
	shell.call("go", "cultivate")
	shell.call("refresh")
