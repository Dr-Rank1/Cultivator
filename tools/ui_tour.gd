extends Node

## Stages game states and photographs each screen for visual review.

const SIZES: Dictionary = {
	"s": Vector2i(720, 1280), "m": Vector2i(1080, 1920), "l": Vector2i(1080, 2400)
}

const Stage: GDScript = preload("res://tests/ui_stage.gd")
const More: GDScript = preload("res://tools/ui_tour_more.gd")
const Contrast: GDScript = preload("res://tools/ui_contrast.gd")

var out: String = ""
var only: PackedStringArray = []
var view: SubViewport
var shell: Control
var tag: String = ""
var _contrast: Dictionary = {}


func run(args: PackedStringArray) -> void:
	out = args[0]
	DirAccess.make_dir_recursive_absolute(out)
	var sizes: String = args[1] if args.size() > 1 else "m"
	if args.size() > 2 and args[2] != "all":
		only = args[2].split(",")
	if args.size() > 3 and args[3] == "large":
		Settings.large_text = true
	for key: String in sizes.split(","):
		var size: Vector2i = SIZES[key]
		tag = "%dx%d" % [size.x, size.y]
		view = SubViewport.new()
		view.size = size
		view.size_2d_override = Vector2i(1080, int(1080.0 * size.y / size.x))
		view.size_2d_override_stretch = true
		view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		add_child(view)
		GameSession.begin_fresh()
		shell = (load("res://Main.tscn") as PackedScene).instantiate()
		view.add_child(shell)
		await _tour()
		view.queue_free()
		await get_tree().process_frame


func _want(shot: String) -> bool:
	if only.is_empty():
		return true
	for f: String in only:
		if shot.begins_with(f) or f.begins_with(shot + "_"):
			return true
	return false


func _wait(t: float) -> void:
	await get_tree().create_timer(t, true, false, true).timeout


func _shot(shot: String, wait: float = 0.7) -> void:
	await _wait(wait)
	await RenderingServer.frame_post_draw
	var image: Image = view.get_texture().get_image()
	image.save_png("%s/%s_%s.png" % [out, shot, tag])
	if tag == "1080x1920":
		var top: Control = shell
		if CeremonyDirector.main.busy():
			top = CeremonyDirector.main.current
		elif SheetHost.main.is_open():
			top = SheetHost.main.body().get_parent().get_parent()
		elif shell.get("overlay") != null:
			top = shell.get("overlay")
		_contrast[shot] = Contrast.measure(top, image)
		var file: FileAccess = FileAccess.open(out + "/contrast.json", FileAccess.WRITE)
		file.store_string(JSON.stringify(_contrast, " "))
	print("saved ", shot, " ", tag)


func _send(kind: String, payload: Dictionary = {}) -> SimResult:
	return Game.send(SimCommand.new(kind, payload))


func _tour() -> void:
	var title: Control = shell.get("overlay")
	if _want("loading"):
		# A slow first frame can outlast the stroke, so keep the menu back.
		title.set("_ready_now", true)
		await _shot("loading", 0.3)
		title.set("_ready_now", false)
	title.call("show_menu")
	if _want("title"):
		await _shot("title")
	_send("choose_origin", {"origin_id": "orphan"})
	shell.call("enter")
	if _want("newlife"):
		await _shot("newlife")
	_send("set_name", {"name": "Wen Lan"})
	_send("begin_life")
	shell.call("enter")
	var s: GameState = Game.sim.state
	s.qi = Game.sim.stage_cost() * 0.6
	if _want("home_start"):
		await _shot("home_start")
	Stage.mid(s)
	await _wait(0.3)
	CeremonyDirector.main.clear()
	shell.call("go", "cultivate")
	shell.call("refresh")
	await _home(s)
	for id: String in Nav.PAGES:
		if id not in ["cultivate", "realm"] and _want(id):
			CeremonyDirector.main.clear()
			shell.call("go", id)
			await _shot(id, 1.2)
	await More.new(self).run()


func _home(s: GameState) -> void:
	if _want("home"):
		CeremonyDirector.main.hold(true)
		await _shot("home")
		var page: Control = shell.get("page")
		page.call("_on_action")
		s.breath_phase = 0.0
		page.call("_tap")
		await _shot("home_breath", 0.3)
		page.call("_breathe", false)
		var keep: float = s.qi
		s.qi = Game.sim.stage_cost()
		shell.call("refresh")
		await _shot("home_full", 1.0)
		s.qi = keep
		shell.call("refresh")
		CeremonyDirector.main.clear()
		CeremonyDirector.main.hold(false)
	if _want("cer") or ",".join(only).contains("cer_"):
		var specs: Dictionary = Stage.ceremonies()
		for id: String in specs:
			if _want("cer_" + id):
				Nav.celebrate(specs[id])
				await _wait(0.2)
				CeremonyDirector.main.skip()
				await _shot("cer_" + id, 1.0)
				CeremonyDirector.main.clear()
