extends GutTest


func test_theme_controls_publish_their_visible_text() -> void:
	var button: Button = InkTheme.button("Breathe")
	var label: Label = InkTheme.label("Qi", 32, InkTheme.INK)
	assert_eq(button.accessibility_name, "Breathe")
	assert_eq(label.accessibility_name, "Qi")
	button.free()
	label.free()


func test_sync_updates_a_changed_label() -> void:
	var host: Control = Control.new()
	var label: Label = InkTheme.label("Old", 32, InkTheme.INK)
	host.add_child(label)
	label.text = "New"
	InkTheme.sync_access(host)
	assert_eq(label.accessibility_name, "New")
	host.free()


func test_fonts_use_their_named_weights() -> void:
	var tag: int = TextServerManager.get_primary_interface().name_to_tag("wght")
	var ui: FontVariation = InkTheme.ui_font() as FontVariation
	var display: FontVariation = InkTheme.display_font() as FontVariation
	assert_eq(int(ui.variation_opentype.get(tag, 0)), 400)
	assert_eq(int(display.variation_opentype.get(tag, 0)), 600)


func test_combat_labels_scale_once_with_large_text() -> void:
	var was_large: bool = Settings.large_text
	Settings.large_text = true
	var screen: Control = Control.new()
	screen.set_script(load("res://ui/combat_screen.gd"))
	screen.visible = false
	add_child_autofree(screen)
	var label: Label = screen.get("_player_hp")
	assert_eq(label.get_theme_font_size("font_size"), 48)
	Settings.large_text = was_large


func test_alchemy_keeps_buttons_and_errors_across_frames() -> void:
	var screen: PanelContainer = PanelContainer.new()
	screen.set_script(load("res://ui/alchemy_screen.gd"))
	add_child_autofree(screen)
	screen.call("open")
	var list: VBoxContainer = screen.get("_list")
	var first: Node = list.get_child(0)
	screen.call("_brew", "no_such_recipe")
	var body: Label = screen.get("_body")
	var shown: String = body.text
	screen.call("refresh")
	assert_eq(list.get_child(0), first)
	assert_false(first.is_queued_for_deletion())
	assert_ne(str(screen.get("_error_key")), "")
	assert_eq(body.text, shown)


func test_ink_effects_return_after_reduced_motion() -> void:
	var was_reduced: bool = Settings.reduced_motion
	var was_high: bool = Settings.fx_high
	Settings.fx_high = true
	var fx: InkFx = InkFx.new()
	add_child_autofree(fx)
	Settings.reduced_motion = true
	fx._process(0.1)
	assert_false(fx.visible)
	Settings.reduced_motion = false
	fx._process(0.1)
	assert_true(fx.visible)
	Settings.reduced_motion = was_reduced
	Settings.fx_high = was_high


func test_assisted_playthrough_reaches_qi_condensation() -> void:
	var content: ContentDB = ContentDB.new()
	content.load_from_dir()
	var bot_script: GDScript = load("res://tools/bot_player.gd")
	var bot: RefCounted = bot_script.new(content, "casual", 1)
	bot.set("stop_realm", "qi_condensation")
	bot.set("timing_assist", true)
	var row: Dictionary = bot.play()
	assert_false(bool(row.get("soft_lock", false)))
	assert_eq(str(row.get("realm_id", "")), "qi_condensation")
	assert_gt(int(row.get("trib_ascends", 0)), 0)


func test_timing_assist_widens_guard_window() -> void:
	var content: ContentDB = ContentDB.new()
	content.load_from_dir()
	var plain: int = TribulationMath.guard_window({"dao_heart": 50.0}, content)
	var assisted: int = TribulationMath.guard_window(
		{"dao_heart": 50.0, "timing_assist": true}, content
	)
	assert_gt(assisted, plain)
