extends SceneTree

## Captures raw 1080x1920 store screenshots. This overwrites the local save, so run it
## with APPDATA pointed at an empty folder:
## godot --path . -s res://tools/capture_store.gd -- <output_dir>

var _out: String = ""
var _scene: Node
var _game: Node


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	_game = root.get_node("Game")
	if args.is_empty() or _game.sim.state.life_started:
		push_error("Pass an output folder and use an empty save folder.")
		quit(1)
		return
	_out = args[0]
	DisplayServer.window_set_size(Vector2i(1080, 1920))
	root.size = Vector2i(1080, 1920)
	_scene = (load("res://Main.tscn") as PackedScene).instantiate()
	root.add_child(_scene)
	await create_timer(0.5).timeout
	_scene.get("_new_life").call("_on_origin", "orphan")
	await _shot("newlife")
	_send("set_name", {"name": "Wen"})
	_send("begin_life")
	_send("tutorial_skip")
	for hint: Dictionary in _game.content.tutorial_hints:
		_game.sim.state.hints_seen[str(hint["id"])] = true
	_scene.call("_refresh_visibility")
	for button: Node in _scene.get("_cultivate").find_children("*", "Button", true, false):
		if (button as Button).text.begins_with("Debug"):
			(button as Button).visible = false
	await _early()
	await _late()
	quit(0)


func _early() -> void:
	var state: GameState = _game.sim.state
	_jump("foundation")
	state.stage_index = 4
	state.age_years = 23.0
	state.stones = 2500.0
	state.qi = _game.sim.stage_cost() * 0.72
	for item: String in ["herbs", "cloudmoss", "beast_core", "heal_pill", "qi_pill"]:
		ItemBag.add(state, _game.content, item, 8.0)
	await _shot("cultivate")
	_scene.call("_start_fight", "terrace_wolf")
	await create_timer(0.3).timeout
	_game.send_combat("cast", {"technique_id": "basic_strike"})
	await create_timer(0.5).timeout
	_game.send_combat("cast", {"technique_id": "cinder_palm"})
	await _shot("combat", 0.15)
	_scene.call("_close_combat")
	_scene.call("_open_item", "alchemy")
	_scene.get("_alchemy").call("_brew", "qi_pill")
	await _shot("alchemy")
	_scene.get("_alchemy").call("_close")
	_scene.call("_open_event", "mei_herbs", "res://data/events/mei_herbs.dialogue")
	await _shot("event", 1.5)
	_scene.get("_balloon").visible = false
	_scene.set("_event_id", "")


func _late() -> void:
	var state: GameState = _game.sim.state
	_jump("foundation")
	_game.start_tribulation({})
	await create_timer(0.3).timeout
	while _game.tribulation.state.act == 1:
		TribulationPolicy.act(_game.tribulation, "manual_optimal")
		_game.tribulation.tick()
	await _shot("heart")
	_game.tribulation.state.outcome = "ascend"
	_game.finish_tribulation()
	_scene.call("_close_tribulation")
	state.stones = 50000.0
	state.age_years = 41.0
	_send("join_sect", {"sect_id": "jade_furnace"})
	_scene.call("_on_tab", "sect")
	await _shot("sect")
	_jump("core")
	state.stage_index = 2
	state.age_years = 96.0
	_scene.call("_on_tab", "adventure")
	_scene.call("_open_realm")
	_scene.get("_realm").call("_start", 1)
	await _shot("realm")


func _send(kind: String, payload: Dictionary = {}) -> void:
	var result: SimResult = _game.send(SimCommand.new(kind, payload))
	if not result.ok:
		push_warning("%s failed: %s" % [kind, result.error_key])


func _shot(tag: String, wait: float = 0.7) -> void:
	await create_timer(wait).timeout
	_scene.get("_toast").visible = false
	await process_frame
	await RenderingServer.frame_post_draw
	var image: Image = root.get_viewport().get_texture().get_image()
	image.convert(Image.FORMAT_RGB8)
	image.save_png(_out.path_join("%s.png" % tag))
	print("saved ", tag)


func _jump(gate: String) -> void:
	(load("res://debug/debug_hooks.gd") as GDScript).call("jump", gate)
