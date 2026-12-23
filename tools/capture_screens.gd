extends SceneTree

## Captures the main scene at two portrait sizes for art review.


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var packed: PackedScene = load("res://Main.tscn") as PackedScene
	if packed == null:
		push_error("Main.tscn missing")
		quit(1)
		return
	await _capture(packed, Vector2i(720, 1280))
	await _capture(packed, Vector2i(1080, 1920))
	quit(0)


func _capture(packed: PackedScene, size: Vector2i) -> void:
	DisplayServer.window_set_size(size)
	root.size = size
	var scene: Node = packed.instantiate()
	root.add_child(scene)
	for _i: int in 12:
		await process_frame
	await create_timer(0.7).timeout
	var image: Image = root.get_viewport().get_texture().get_image()
	var path: String = "user://shot_%dx%d.png" % [size.x, size.y]
	image.save_png(path)
	print(
		"saved ",
		path,
		" ",
		image.get_width(),
		"x",
		image.get_height(),
		" window=",
		DisplayServer.window_get_size()
	)
	scene.queue_free()
	await process_frame
	await process_frame
