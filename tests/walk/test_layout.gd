extends GutTest

## Layout regressions found by the visual review.

const Stage: GDScript = preload("res://tests/ui_stage.gd")

var shell: Control
var s: GameState
var _store: SaveStore
var _sim: GameSim
var _view: SubViewport


func before_all() -> void:
	_store = Save.store
	_sim = Game.sim
	Save.store = SaveStore.new(MemorySaveFs.new(), "user://test_ui")
	GameSession.begin_fresh()
	_view = SubViewport.new()
	_view.size = Vector2i(1080, 1920)
	add_child(_view)
	shell = (load("res://Main.tscn") as PackedScene).instantiate()
	_view.add_child(shell)
	s = Stage.begin()
	Stage.mid(s)
	shell.call("enter")
	CeremonyDirector.main.hold(true)
	CeremonyDirector.main.clear()


func after_all() -> void:
	_view.free()
	GameSession.begin_fresh()
	Game.sim = _sim
	Save.store = _store
	Feel.clear_toasts()
	Engine.max_fps = 0


func test_short_sheets_show_everything() -> void:
	for kind: String in ["profile", "gifts", "node", "regions", "building", "heavens", "forge"]:
		var sheet: LiveSheet = Nav.sheet(kind, Stage.sheet_arg(kind))
		await wait_process_frames(6)
		var scroller: ScrollContainer = sheet.body.get_parent()
		var panel: Control = scroller.get_parent().get_parent()
		var need: float = sheet.body.get_combined_minimum_size().y
		var full: bool = panel.size.y >= 1920.0 * Tokens.px("sheet_max") - 24.0
		assert_true(
			full or scroller.size.y >= need - 1.0,
			"%s shows %s of %s in a %s sheet" % [kind, scroller.size.y, need, panel.size.y]
		)
		Nav.close_all()


func test_whole_route_is_visible() -> void:
	Nav.go("adventure")
	await wait_process_frames(4)
	var page: Control = shell.get("page")
	var field: Control = page.get("_field")
	var seen: Rect2 = (field.get_parent() as Control).get_global_rect()
	var nodes: Dictionary = page.get("_nodes")
	assert_gt(nodes.size(), 0)
	for id: String in nodes:
		var box: Rect2 = (nodes[id] as Control).get_global_rect()
		assert_true(seen.encloses(box), "%s at %s is outside %s" % [id, box, seen])
	Nav.go("cultivate")


func test_own_rank_is_on_screen() -> void:
	Nav.go("rankings")
	await wait_process_frames(4)
	var page: Page = shell.get("page")
	var seen: Rect2 = (page.list.get_parent().get_parent() as Control).get_global_rect()
	var found: bool = false
	for node: Node in page.list.get_children():
		if node is RewardRow and (node as RewardRow).theme_type_variation == &"RowCardOn":
			found = seen.encloses((node as Control).get_global_rect())
	assert_true(found, "the player's row is below the fold")
	Nav.go("cultivate")
