class_name ShellFlow
extends RefCounted

## Back handling, safe area, and end of life for the shell.


static func inset(host: Control, safe: MarginContainer) -> void:
	ShellChrome.apply_safe_area(host, safe)
	for side: String in ["left", "right", "top", "bottom"]:
		var key: String = "margin_" + side
		var least: int = 36 if side == "top" else 24
		var value: int = safe.get_theme_constant(key)
		safe.add_theme_constant_override(key, value if value > least else 0)


static func back(shell: Control) -> void:
	var director: CeremonyDirector = shell.get("director")
	var sheets: SheetHost = SheetHost.main
	var overlay: Control = shell.get("overlay")
	if director.busy():
		if director.beat == "reward":
			director.finish()
		else:
			director.skip()
		return
	if sheets.is_open():
		if sheets.top_tag() != "death":
			Feel.cue("back")
			sheets.close()
		return
	if overlay != null:
		overlay.call("back")
		return
	var history: Array[String] = shell.get("history")
	var page_id: String = shell.get("page_id")
	var action: String = BackNav.decide({"tab": page_id})
	if not history.is_empty():
		Feel.cue("back")
		shell.call("_open", history.pop_back(), "")
	elif action == "cultivate":
		Feel.cue("back")
		shell.call("go", "cultivate")
	else:
		leave(shell)


static func leave(host: Node) -> void:
	SheetHost.main.confirm(
		Ui.t("ui.exit_title"),
		Ui.t("ui.exit_body"),
		Ui.t("ui.exit_confirm"),
		func() -> void: host.get_tree().quit()
	)


static func death() -> void:
	if SheetHost.main.top_tag() == "death" or CeremonyDirector.main.busy():
		return
	Nav.close_all()
	var body: VBoxContainer = SheetHost.main.open(Ui.t("ui.death_title"), "death")
	body.add_child(Ui.center(SealStamp.new(Look.glyph("soul"), "azure", 160)))
	body.add_child(Ui.note(Ui.t("ui.death_body"), true))
	SheetHost.main.actions().add_child(
		Kit.primary(Ui.t("ui.karmic_return"), rebirth.bind("karmic_return"))
	)


static func rebirth(command: String) -> void:
	Nav.close_all()
	var result: SimResult = Game.send(SimCommand.new(command))
	if not result.ok:
		Feel.toast(Ui.t(result.error_key), "error")
		return
	Nav.celebrate(Moments.rebirth(result.data))
