extends SceneTree

## Captures the new-life screen with Godot pseudolocalization enabled.


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	ProjectSettings.set_setting(
		"internationalization/pseudolocalization/use_pseudolocalization", true
	)
	ProjectSettings.set_setting(
		"internationalization/pseudolocalization/replace_with_accents", true
	)
	ProjectSettings.set_setting("internationalization/pseudolocalization/expansion_ratio", 0.3)
	TranslationServer.set_pseudolocalization_enabled(true)
	var packed: PackedScene = load("res://Main.tscn") as PackedScene
	DisplayServer.window_set_size(Vector2i(720, 1280))
	root.size = Vector2i(720, 1280)
	var scene: Node = packed.instantiate()
	root.add_child(scene)
	for _i: int in 12:
		await process_frame
	await create_timer(0.6).timeout
	var image: Image = root.get_viewport().get_texture().get_image()
	image.save_png("user://shot_pseudo_720.png")
	print("saved pseudo ", image.get_width(), "x", image.get_height())
	quit()
