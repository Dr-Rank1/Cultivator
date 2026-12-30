extends SceneTree

## Captures raw 1080x1920 store screenshots through the review tour. This overwrites the
## local save, so run it with APPDATA pointed at an empty folder:
## godot --path . -s res://tools/capture_store.gd -- <output_dir>

const SHOTS: Dictionary = {
	"newlife": "newlife",
	"home": "cultivate",
	"duel": "combat",
	"alchemy": "alchemy",
	"event": "event",
	"trial_heart": "heart",
	"sect_board": "sect",
	"realm_map": "realm",
}


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	if args.is_empty() or root.get_node("Game").sim.state.life_started:
		push_error("Pass an output folder and use an empty save folder.")
		quit(1)
		return
	var driver: Node = (load("res://tools/ui_tour.gd") as GDScript).new()
	root.add_child(driver)
	var only: String = "newlife,home,duel,alchemy,event,trial_heart,sect_,realm"
	await driver.call("run", PackedStringArray([args[0], "m", only]))
	for shot: String in SHOTS:
		var image: Image = Image.load_from_file(args[0].path_join(shot + "_1080x1920.png"))
		image.convert(Image.FORMAT_RGB8)
		image.save_png(args[0].path_join(str(SHOTS[shot]) + ".png"))
	quit(0)
