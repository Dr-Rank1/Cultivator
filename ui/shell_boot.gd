class_name ShellBoot
extends RefCounted

## Builds shell screens the first time they are needed.


static func tab_screen(
	column: VBoxContainer, tabs: HBoxContainer, tab_id: String
) -> ScrollContainer:
	var screen: ScrollContainer = ScrollContainer.new()
	screen.set_script(load("res://ui/%s_screen.gd" % _tab_script(tab_id)))
	screen.clip_contents = true
	screen.size_flags_vertical = Control.SIZE_EXPAND_FILL
	screen.visible = false
	column.add_child(screen)
	column.move_child(tabs.get_parent(), column.get_child_count() - 1)
	return screen


static func training(column: VBoxContainer, tabs: HBoxContainer) -> ScrollContainer:
	var screen: ScrollContainer = ScrollContainer.new()
	screen.set_script(load("res://ui/training_screen.gd"))
	screen.visible = false
	column.add_child(screen)
	column.move_child(tabs.get_parent(), column.get_child_count() - 1)
	return screen


static func combat(host: Control) -> Control:
	var screen: Control = Control.new()
	screen.set_script(load("res://ui/combat_screen.gd"))
	screen.visible = false
	host.add_child(screen)
	return screen


static func panel(host: Control, script_path: String) -> PanelContainer:
	var screen: PanelContainer = PanelContainer.new()
	screen.set_script(load(script_path))
	host.add_child(screen)
	return screen


static func tribulation(host: Control) -> Control:
	var screen: Control = Control.new()
	screen.set_script(load("res://ui/tribulation_screen.gd"))
	screen.visible = false
	host.add_child(screen)
	return screen


static func ensure(shell: Control, kind: String) -> void:
	match kind:
		"adventure", "cave", "sect", "dao":
			_ensure_tab(shell, kind)
		"training":
			_ensure_training(shell)
		"combat":
			_ensure_combat(shell)
		"prep":
			_ensure_prep(shell)
		"tribulation":
			_ensure_tribulation(shell)
		"items":
			_ensure_items(shell)
		"realm":
			_ensure_realm(shell)
		"balloon":
			_ensure_balloon(shell)


static func _ensure_tab(shell: Control, tab_id: String) -> void:
	var field: String = "_sealed" if tab_id == "dao" else "_%s" % tab_id
	if shell.get(field) != null:
		return
	var column: VBoxContainer = shell.get("_column") as VBoxContainer
	var tabs: HBoxContainer = shell.get("_tabs") as HBoxContainer
	var screen: ScrollContainer = tab_screen(column, tabs, tab_id)
	shell.set(field, screen)
	if tab_id == "adventure":
		screen.connect("fight_requested", shell._start_fight)
		screen.connect("realm_requested", shell._open_realm)
		screen.connect("event_requested", shell._open_event)
		screen.connect("toast_requested", shell._show_toast)
	elif tab_id == "sect":
		screen.connect("fight_requested", shell._start_fight)


static func _ensure_training(shell: Control) -> void:
	if shell.get("_training") != null:
		return
	var screen: ScrollContainer = training(
		shell.get("_column") as VBoxContainer, shell.get("_tabs") as HBoxContainer
	)
	shell.set("_training", screen)
	screen.connect("fight_requested", shell._start_fight)
	screen.connect("closed", shell._set_training.bind(false))


static func _ensure_combat(shell: Control) -> void:
	if shell.get("_combat") != null:
		return
	var screen: Control = combat(shell)
	shell.set("_combat", screen)
	screen.connect("closed", shell._close_combat)


static func _ensure_prep(shell: Control) -> void:
	if shell.get("_prep") != null:
		return
	var screen: PanelContainer = panel(shell, "res://ui/tribulation_prep_screen.gd")
	shell.set("_prep", screen)
	screen.connect("closed", shell._close_prep)
	screen.connect("begun", shell._start_tribulation)


static func _ensure_tribulation(shell: Control) -> void:
	if shell.get("_tribulation") != null:
		return
	var screen: Control = tribulation(shell)
	shell.set("_tribulation", screen)
	screen.connect("closed", shell._close_tribulation)
	screen.connect("retry_prep", shell._open_prep)


static func _ensure_items(shell: Control) -> void:
	if shell.get("_bag") != null:
		return
	var items: Dictionary = ShellChrome.attach_item_screens(shell)
	var bag: PanelContainer = items["bag"]
	var alchemy: PanelContainer = items["alchemy"]
	var artifacts: PanelContainer = items["artifacts"]
	shell.set("_bag", bag)
	shell.set("_alchemy", alchemy)
	shell.set("_artifacts", artifacts)
	bag.connect("alchemy_requested", shell._open_item.bind("alchemy"))
	bag.connect("artifacts_requested", shell._open_item.bind("artifacts"))
	alchemy.connect("closed", bag.refresh)
	artifacts.connect("closed", bag.refresh)


static func _ensure_realm(shell: Control) -> void:
	if shell.get("_realm") != null:
		return
	var screen: PanelContainer = panel(shell, "res://ui/realm_screen.gd")
	shell.set("_realm", screen)
	screen.connect("fight_requested", shell._start_fight)
	screen.connect("closed", shell._refresh_visibility)


static func _ensure_balloon(shell: Control) -> void:
	if shell.get("_balloon") != null:
		return
	var screen: PanelContainer = panel(shell, "res://ui/dialogue_balloon.gd")
	shell.set("_balloon", screen)
	screen.connect("finished", shell._on_event_finished)
	screen.connect("fight_requested", shell._start_fight)


static func _tab_script(tab_id: String) -> String:
	if tab_id == "dao":
		return "dao"
	return tab_id
