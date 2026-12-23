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
