class_name ShellChrome
extends RefCounted

## Shared shell overlays and safe-area margins.


static func overlay(
	host: Control, title: String, body: String, action: String, handler: Callable
) -> PanelContainer:
	var panel: PanelContainer = PanelContainer.new()
	panel.visible = false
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


static func offline_text() -> String:
	return (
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
