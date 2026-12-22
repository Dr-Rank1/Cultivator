class_name ShellChrome
extends RefCounted

## Shared shell overlays and safe-area margins.


static func overlay(
	host: Control, title: String, body: String, action: String, handler: Callable
) -> PanelContainer:
	var panel: PanelContainer = PanelContainer.new()
	panel.visible = false
	panel.z_index = 7
	panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	host.add_child(panel)
	var pad: MarginContainer = MarginContainer.new()
	pad.name = "Pad"
	pad.add_theme_constant_override("margin_left", 48)
	pad.add_theme_constant_override("margin_right", 48)
	pad.add_theme_constant_override("margin_top", 240)
	pad.add_theme_constant_override("margin_bottom", 240)
	panel.add_child(pad)
	var box: VBoxContainer = VBoxContainer.new()
	box.name = "Box"
	box.add_theme_constant_override("separation", 20)
	pad.add_child(box)
	box.add_child(InkTheme.label(title, 48, InkTheme.INK, true))
	var body_label: Label = InkTheme.label(body, 32, InkTheme.INK)
	body_label.name = "Body"
	box.add_child(body_label)
	var button: Button = InkTheme.button(action)
	button.pressed.connect(handler)
	box.add_child(button)
	return panel


static func attach_item_screens(host: Control) -> Dictionary:
	var bag: PanelContainer = PanelContainer.new()
	bag.set_script(load("res://ui/bag_screen.gd"))
	host.add_child(bag)
	var alchemy: PanelContainer = PanelContainer.new()
	alchemy.set_script(load("res://ui/alchemy_screen.gd"))
	host.add_child(alchemy)
	var artifacts: PanelContainer = PanelContainer.new()
	artifacts.set_script(load("res://ui/artifact_screen.gd"))
	host.add_child(artifacts)
	return {"bag": bag, "alchemy": alchemy, "artifacts": artifacts}


static func refresh_tab(screen: ScrollContainer) -> void:
	if screen != null and screen.visible and screen.has_method("refresh"):
		screen.call("refresh")


static func show_tab(screen: ScrollContainer, shown: bool) -> void:
	if screen != null:
		screen.visible = shown


static func add_tabs(column: VBoxContainer, handler: Callable) -> HBoxContainer:
	var panel: PanelContainer = PanelContainer.new()
	panel.z_index = 2
	column.add_child(panel)
	var tabs: HBoxContainer = HBoxContainer.new()
	tabs.add_theme_constant_override("separation", 8)
	panel.add_child(tabs)
	for tab_id: String in ["cultivate", "adventure", "cave", "sect", "dao"]:
		var button: Button = InkTheme.button(TranslationServer.translate("ui.%s" % tab_id))
		button.pressed.connect(handler.bind(tab_id))
		tabs.add_child(button)
	return tabs


static func show_tabs(tabs: HBoxContainer, shown: bool) -> void:
	tabs.visible = shown
	tabs.get_parent().visible = shown


static func open_item(
	which: String, bag: PanelContainer, alchemy: PanelContainer, artifacts: PanelContainer
) -> void:
	if which == "bag":
		bag.call("open")
	elif which == "alchemy":
		alchemy.call("open")
	else:
		artifacts.call("open")


static func attach_play(host: Control) -> Dictionary:
	var prep: PanelContainer = PanelContainer.new()
	prep.set_script(load("res://ui/tribulation_prep_screen.gd"))
	host.add_child(prep)
	var tribulation: Control = Control.new()
	tribulation.set_script(load("res://ui/tribulation_screen.gd"))
	tribulation.visible = false
	host.add_child(tribulation)
	var balloon: PanelContainer = PanelContainer.new()
	balloon.set_script(load("res://ui/dialogue_balloon.gd"))
	host.add_child(balloon)
	var toast: PanelContainer = PanelContainer.new()
	toast.set_script(load("res://ui/result_toast.gd"))
	host.add_child(toast)
	return {
		"prep": prep,
		"tribulation": tribulation,
		"balloon": balloon,
		"toast": toast,
		"tutorial": attach_tutorial(host),
	}


static func attach_tutorial(host: Control) -> PanelContainer:
	var tutorial: PanelContainer = PanelContainer.new()
	tutorial.set_script(load("res://ui/tutorial_overlay.gd"))
	host.add_child(tutorial)
	return tutorial


static func achievement_toast(event: SimEvent) -> String:
	if event.kind != "achievement":
		return ""
	var ach_id: String = str(event.payload.get("id", ""))
	var row: Dictionary = Game.content.achievements.get(ach_id, {})
	return TranslationServer.translate(str(row.get("name_key", "ui.achievements")))


static func attach_home_screens(column: VBoxContainer) -> Dictionary:
	var cave: ScrollContainer = ScrollContainer.new()
	cave.set_script(load("res://ui/cave_screen.gd"))
	cave.clip_contents = true
	cave.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(cave)
	var sect: ScrollContainer = ScrollContainer.new()
	sect.set_script(load("res://ui/sect_screen.gd"))
	sect.clip_contents = true
	sect.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(sect)
	return {"cave": cave, "sect": sect}


static func offline_text() -> String:
	var text: String = (
		"%s %s\n%s %s\n%s %s"
		% [
			TranslationServer.translate("ui.offline_away"),
			(
				"%s %s"
				% [
					NumberFormat.format(Game.offline_seconds),
					TranslationServer.translate("ui.seconds"),
				]
			),
			TranslationServer.translate("ui.offline_qi"),
			NumberFormat.format(Game.offline_qi),
			TranslationServer.translate("ui.offline_age"),
			NumberFormat.format(Game.offline_years),
		]
	)
	if Game.sim != null and Game.sim.state.cave_notice != "":
		var building: Dictionary = Game.content.cave_buildings.get(Game.sim.state.cave_notice, {})
		var name_key: String = str(building.get("name_key", "ui.cave_finished"))
		text += (
			"\n%s: %s"
			% [
				TranslationServer.translate("ui.cave_finished"),
				TranslationServer.translate(name_key),
			]
		)
	return text


static func apply_safe_area(host: Control, margin: MarginContainer) -> void:
	var window_size: Vector2i = DisplayServer.window_get_size()
	var safe: Rect2i = DisplayServer.get_display_safe_area()
	var view: Vector2 = host.get_viewport().get_visible_rect().size
	var scale_x: float = view.x / maxf(float(window_size.x), 1.0)
	var scale_y: float = view.y / maxf(float(window_size.y), 1.0)
	var left: int = maxi(int(float(safe.position.x) * scale_x), 24)
	var top: int = maxi(int(float(safe.position.y) * scale_y), 36)
	var right: int = maxi(int(float(window_size.x - safe.end.x) * scale_x), 24)
	var bottom: int = maxi(int(float(window_size.y - safe.end.y) * scale_y), 24)
	margin.add_theme_constant_override("margin_left", left)
	margin.add_theme_constant_override("margin_top", top)
	margin.add_theme_constant_override("margin_right", right)
	margin.add_theme_constant_override("margin_bottom", bottom)
