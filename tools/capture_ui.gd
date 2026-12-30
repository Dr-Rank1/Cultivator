extends SceneTree

## Captures UI review shots. Overwrites the local save, so point APPDATA at a scratch folder.
## godot --path . -s res://tools/capture_ui.gd -- <out_dir> [sizes] [filter]


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	var driver: Node = (load("res://tools/ui_tour.gd") as GDScript).new()
	if driver == null:
		quit(1)
		return
	root.add_child(driver)
	await driver.call("run", args)
	quit(0)
