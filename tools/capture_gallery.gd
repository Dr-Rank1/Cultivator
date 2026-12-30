extends SceneTree

## Captures a demo scene at three phone sizes.
## godot --path . -s res://tools/capture_gallery.gd -- <scene> <out_dir>

const SIZES: Array[Vector2i] = [Vector2i(720, 1280), Vector2i(1080, 1920), Vector2i(1080, 2400)]


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	var out: String = args[1]
	DirAccess.make_dir_recursive_absolute(out)
	for size: Vector2i in SIZES:
		var view: SubViewport = SubViewport.new()
		view.size = size
		view.size_2d_override = Vector2i(1080, int(1080.0 * size.y / size.x))
		view.size_2d_override_stretch = true
		view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		root.add_child(view)
		var scene: Control = (load(args[0]) as PackedScene).instantiate()
		view.add_child(scene)
		await create_timer(0.6).timeout
		var scroller: ScrollContainer = scene.get("scroller")
		var page: int = 0
		while true:
			await _shot(view, "%s/%dx%d_%d.png" % [out, size.x, size.y, page])
			if scroller == null:
				break
			var before: int = scroller.scroll_vertical
			scroller.scroll_vertical += int(scroller.size.y * 0.9)
			if scroller.scroll_vertical == before or page > 8:
				break
			page += 1
			await create_timer(0.2).timeout
		if scene.has_method("_open_sheet"):
			scene.call("_open_sheet")
			await create_timer(0.5).timeout
			await _shot(view, "%s/%dx%d_sheet.png" % [out, size.x, size.y])
		view.queue_free()
		await process_frame
	quit(0)


func _shot(view: SubViewport, path: String) -> void:
	await process_frame
	await RenderingServer.frame_post_draw
	view.get_texture().get_image().save_png(path)
	print("saved ", path)
