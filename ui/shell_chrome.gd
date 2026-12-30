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
		button.name = tab_id
		button.pressed.connect(handler.bind(tab_id))
		tabs.add_child(button)
	return tabs


static func show_tabs(tabs: HBoxContainer, shown: bool, active: String = "") -> void:
	for tab: Button in tabs.get_children():
		BrushFrame.style_tab(tab, str(tab.name) == active)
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
			LocaleText.count("unit.second", roundf(Game.offline_seconds)),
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
	if Game.sim != null and SpiritPuppet.report(Game.sim.state) > 0:
		var done: String = NumberFormat.format(float(SpiritPuppet.report(Game.sim.state)))
		text += "\n" + TranslationServer.translate("ui.puppet_report") % done
	return text


static func add_paper(host: Control) -> void:
	var background: ColorRect = ColorRect.new()
	background.color = InkTheme.PAPER
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	host.add_child(background)
	add_backdrop(host)
	InkFx.attach(host)


static func add_backdrop(host: Control, region_id: String = "misty_woods") -> TextureRect:
	var backdrop: TextureRect = TextureRect.new()
	backdrop.name = "Backdrop"
	backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	backdrop.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	backdrop.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	backdrop.texture = ArtCatalog.region_bg(region_id)
	backdrop.modulate = Color(1, 1, 1, 0.38)
	host.add_child(backdrop)
	return backdrop


static func add_night_art(host: Control, art_id: String) -> TextureRect:
	var backdrop: TextureRect = add_backdrop(host, art_id)
	backdrop.modulate = Color(1, 1, 1, 0.55)
	return backdrop


static func pace(fighting: bool) -> void:
	Engine.max_fps = 60 if fighting else 30
	OS.low_processor_usage_mode = not fighting


static func refresh_fonts(root: Node) -> void:
	for child: Node in root.get_children():
		if child is Label and child.has_meta("base_font"):
			var label: Label = child as Label
			label.add_theme_font_size_override(
				"font_size", Settings.font_size(int(label.get_meta("base_font")))
			)
		elif child is Button and child.has_meta("base_font"):
			var button: Button = child as Button
			button.add_theme_font_size_override(
				"font_size", Settings.font_size(int(button.get_meta("base_font")))
			)
		refresh_fonts(child)


static func diagnostics_text() -> String:
	var seed_text: String = "0"
	if Game.sim != null:
		seed_text = str(Game.sim.state.seed)
	var lines: PackedStringArray = PackedStringArray()
	var log_path: String = OS.get_user_data_dir().path_join("logs").path_join("godot.log")
	if FileAccess.file_exists(log_path):
		var file: FileAccess = FileAccess.open(log_path, FileAccess.READ)
		if file != null:
			lines = file.get_as_text().split("\n")
	var start: int = maxi(lines.size() - 200, 0)
	var tail: PackedStringArray = lines.slice(start)
	return (
		"Ninefold Ascension %s\nGodot %s\nseed %s\n%s"
		% [
			Game.version_text,
			Engine.get_version_info().get("string", ""),
			seed_text,
			"\n".join(tail)
		]
	)


static func banner(art_id: String) -> Control:
	var view: Control = Control.new()
	view.set_script(load("res://ui/ink_banner.gd"))
	view.set("art_id", art_id)
	return view


static func apply_safe_area(host: Control, margin: MarginContainer) -> void:
	var screen_id: int = DisplayServer.window_get_current_screen()
	var screen: Rect2i = Rect2i(
		DisplayServer.screen_get_position(screen_id), DisplayServer.screen_get_size(screen_id)
	)
	var window_rect: Rect2i = Rect2i(
		DisplayServer.window_get_position(), DisplayServer.window_get_size()
	)
	var on_screen: Rect2i = window_rect.intersection(screen)
	var cut: Rect2i = on_screen.intersection(DisplayServer.get_display_safe_area())
	var view: Vector2 = host.get_viewport().get_visible_rect().size
	var scale_x: float = view.x / maxf(float(window_rect.size.x), 1.0)
	var scale_y: float = view.y / maxf(float(window_rect.size.y), 1.0)
	var left_px: int = 0
	var top_px: int = 0
	var right_px: int = 0
	var bottom_px: int = 0
	if cut.size.x > 0 and cut.size.y > 0:
		left_px = _edge_inset(window_rect.position.x, cut.position.x, screen.position.x, true)
		top_px = _edge_inset(window_rect.position.y, cut.position.y, screen.position.y, true)
		right_px = _edge_inset(window_rect.end.x, cut.end.x, screen.end.x, false)
		bottom_px = _edge_inset(window_rect.end.y, cut.end.y, screen.end.y, false)
	margin.add_theme_constant_override("margin_left", maxi(int(float(left_px) * scale_x), 24))
	margin.add_theme_constant_override("margin_top", maxi(int(float(top_px) * scale_y), 36))
	margin.add_theme_constant_override("margin_right", maxi(int(float(right_px) * scale_x), 24))
	margin.add_theme_constant_override("margin_bottom", maxi(int(float(bottom_px) * scale_y), 24))


static func _edge_inset(window_edge: int, safe_edge: int, screen_edge: int, leading: bool) -> int:
	var on_screen: bool = window_edge >= screen_edge if leading else window_edge <= screen_edge
	if not on_screen:
		return 0
	if leading:
		return maxi(safe_edge - window_edge, 0)
	return maxi(window_edge - safe_edge, 0)
