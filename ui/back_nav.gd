class_name BackNav
extends RefCounted

## Android back: close the top sheet, then return to Cultivate, then confirm exit.


static func decide(flags: Dictionary) -> String:
	var action: String = "confirm_exit"
	if bool(flags.get("confirm", false)):
		action = "dismiss_confirm"
	elif bool(flags.get("tribulation", false)) or bool(flags.get("balloon", false)):
		action = "hold"
	elif bool(flags.get("death", false)):
		action = "hold"
	else:
		action = _sheet_action(flags)
	return action


static func _sheet_action(flags: Dictionary) -> String:
	var action: String = ""
	for key: String in [
		"settings",
		"bag",
		"alchemy",
		"artifacts",
		"realm",
		"adventure_sheet",
		"tutorial",
		"prep",
		"offline",
		"training",
		"combat_pause",
	]:
		if action == "" and bool(flags.get(key, false)):
			action = "close_%s" % key
	if action != "":
		return action
	if bool(flags.get("combat", false)):
		return "close_combat" if bool(flags.get("combat_over", false)) else "pause_combat"
	if str(flags.get("tab", "cultivate")) != "cultivate":
		return "cultivate"
	return "confirm_exit"


static func handle(shell: Control) -> void:
	var action: String = decide(_flags(shell))
	match action:
		"dismiss_confirm":
			_confirm_panel(shell).visible = false
		"hold":
			return
		"close_settings":
			(shell.get("_settings") as PanelContainer).visible = false
		"close_bag":
			(shell.get("_bag") as PanelContainer).visible = false
		"close_alchemy":
			(shell.get("_alchemy") as PanelContainer).visible = false
		"close_artifacts":
			(shell.get("_artifacts") as PanelContainer).visible = false
		"close_realm":
			(shell.get("_realm") as PanelContainer).call("_hide")
		"close_adventure_sheet":
			(shell.get("_adventure") as ScrollContainer).call("close_sheet")
		"close_tutorial":
			(shell.get("_tutorial") as PanelContainer).call("_on_skip")
		"close_prep":
			(shell.get("_prep") as PanelContainer).visible = false
		"close_offline":
			shell.call("_on_offline_ok")
		"close_training":
			shell.call("_set_training", false)
		"close_combat_pause":
			(shell.get("_combat") as Control).call("_on_resume")
		"close_combat":
			(shell.get("_combat") as Control).call("_on_close")
		"pause_combat":
			(shell.get("_combat") as Control).call("_on_pause")
		"cultivate":
			shell.call("_on_tab", "cultivate")
		"confirm_exit":
			_confirm_panel(shell).visible = true


static func _flags(shell: Control) -> Dictionary:
	var combat: Control = shell.get("_combat") as Control
	var adventure: ScrollContainer = shell.get("_adventure") as ScrollContainer
	var panels: Variant = combat.get("_panels") if combat != null else null
	var pause_open: bool = false
	if panels != null:
		var pause: PanelContainer = panels.get("pause") as PanelContainer
		pause_open = pause != null and pause.visible
	var combat_over: bool = Game.combat != null and Game.combat.state.outcome != "ongoing"
	return {
		"confirm": _confirm_panel(shell).visible,
		"tribulation": _shown(shell.get("_tribulation")),
		"balloon": _shown(shell.get("_balloon")),
		"death": _shown(shell.get("_death")),
		"settings": _shown(shell.get("_settings")),
		"bag": _shown(shell.get("_bag")),
		"alchemy": _shown(shell.get("_alchemy")),
		"artifacts": _shown(shell.get("_artifacts")),
		"realm": _shown(shell.get("_realm")),
		"adventure_sheet": adventure != null and bool(adventure.call("sheet_open")),
		"tutorial": _shown(shell.get("_tutorial")),
		"prep": _shown(shell.get("_prep")),
		"offline": _shown(shell.get("_offline")),
		"training": _shown(shell.get("_training")),
		"combat_pause": pause_open,
		"combat": combat != null and combat.visible,
		"combat_over": combat_over,
		"tab": str(shell.get("_tab")),
	}


static func _shown(node: Variant) -> bool:
	var control: Control = node as Control
	return control != null and control.visible


static func _confirm_panel(shell: Control) -> PanelContainer:
	if shell.has_meta("exit_confirm"):
		return shell.get_meta("exit_confirm") as PanelContainer
	var panel: PanelContainer = ShellChrome.overlay(
		shell,
		TranslationServer.translate("ui.exit_title"),
		TranslationServer.translate("ui.exit_body"),
		TranslationServer.translate("ui.exit_confirm"),
		func() -> void: shell.get_tree().quit()
	)
	shell.set_meta("exit_confirm", panel)
	return panel
