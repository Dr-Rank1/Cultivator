extends GutTest

## Walks the live shell: every page and sheet, Back, and red dots.

const Stage: GDScript = preload("res://tests/ui_stage.gd")
const UiLint: GDScript = preload("res://tests/ui_lint.gd")

var shell: Control
var s: GameState
var _store: SaveStore
var _sim: GameSim
var _view: SubViewport


func before_all() -> void:
	_store = Save.store
	_sim = Game.sim
	Save.store = SaveStore.new(MemorySaveFs.new(), "user://test_ui")


func after_all() -> void:
	GameSession.begin_fresh()
	Game.sim = _sim
	Save.store = _store
	Feel.clear_toasts()


func before_each() -> void:
	GameSession.begin_fresh()
	_view = SubViewport.new()
	_view.size = Vector2i(1080, 1920)
	add_child(_view)
	shell = (load("res://Main.tscn") as PackedScene).instantiate()
	_view.add_child(shell)


func after_each() -> void:
	Game.combat = null
	Game.tribulation = null
	Game.combat_paused = false
	_view.free()
	await wait_process_frames(1)
	Engine.time_scale = 1.0
	Engine.max_fps = 0


func _enter(mid: bool = true) -> void:
	s = Stage.begin()
	if mid:
		Stage.mid(s)
	shell.call("enter")
	CeremonyDirector.main.clear()


func _page() -> String:
	return shell.get("page_id")


func _back() -> void:
	shell.call("back")


func _lint(root: Node, what: String) -> void:
	var found: Array[String] = UiLint.check(root)
	assert_eq(found.size(), 0, what + ": " + "\n".join(found))
	var lit: int = 0
	for node: Node in root.find_children("*", "Button", true, false):
		var b: FeelButton = node as FeelButton
		if b == null or not b.is_visible_in_tree():
			continue
		if b.theme_type_variation == &"ButtonPrimary" and b.reason == "":
			lit += 1
		if b.mouse_filter != Control.MOUSE_FILTER_IGNORE:
			assert_ne(b.accessibility_name, "", what + " has an unnamed button")
	assert_lte(lit, 1, what + " has more than one primary action")


func _dots(root: Node) -> int:
	var n: int = 0
	for node: Node in root.find_children("*", "Control", true, false):
		if node is RedDot and (node as RedDot).visible and not node.is_queued_for_deletion():
			n += 1
	return n


func test_title_and_new_life() -> void:
	var title: Control = shell.get("overlay")
	title.call("show_menu")
	_lint(title, "title")
	_back()
	assert_eq(SheetHost.main.top_tag(), "confirm")
	_back()
	assert_false(SheetHost.main.is_open())
	shell.call("enter")
	_lint(shell.get("overlay"), "new life")
	_back()
	assert_true((shell.get("overlay") as Control).has_method("show_menu"))


func test_every_page_and_back() -> void:
	_enter()
	Stage.late(s)
	for id: String in Nav.PAGES:
		Nav.go(id)
		assert_eq(_page(), id)
		_lint(shell.get("page"), id)
		CeremonyDirector.main.clear()
		var trail: Array[String] = shell.get("history")
		var want: String = trail.back() if not trail.is_empty() else "cultivate"
		_back()
		if id == "cultivate":
			assert_eq(SheetHost.main.top_tag(), "confirm")
			_back()
		assert_eq(_page(), want, id)
	Stage.send("join_sect", {"sect_id": "azure_sword"})
	s.contribution = 300.0
	Nav.go("sect")
	for tab: String in ["board", "master", "shop"]:
		(shell.get("page") as Control).call("_set_tab", tab)
		_lint(shell.get("page"), "sect " + tab)


func test_every_sheet_and_back() -> void:
	_enter()
	Stage.late(s, "nascent_soul")
	for kind: String in Nav.SHEETS:
		var sheet: LiveSheet = Nav.sheet(kind, Stage.sheet_arg(kind))
		assert_not_null(sheet, kind)
		if sheet == null:
			continue
		assert_gt(sheet.body.get_child_count(), 0, kind)
		_lint(sheet.body.get_parent(), kind)
		_back()
		assert_false(SheetHost.main.is_open(), kind)
	Nav.sheet("profile")
	Nav.sheet("settings")
	_back()
	assert_eq(SheetHost.main.top_tag(), "profile")


func test_locked_tabs_explain_themselves() -> void:
	_enter(false)
	var tabs: TabBarGame = shell.get("tabs")
	assert_ne((tabs.tabs["cave"] as FeelButton).reason, "")
	Nav.go("cave")
	assert_eq(_page(), "cultivate")
	_lint(shell, "fresh home")


func test_dots_follow_claims() -> void:
	_enter()
	CaveFlow.plant_plot(s, Game.content, 0)
	CaveFlow.tick(s, Game.content, 99999.0)
	shell.call("refresh")
	var tabs: TabBarGame = shell.get("tabs")
	assert_eq((tabs.tabs["cave"] as FeelButton).dot.count, 1)
	Nav.go("cave")
	assert_gt(_dots(shell.get("page")), 0)
	Stage.send("claim_all")
	shell.call("refresh")
	for id: String in ["cultivate", "cave", "sect", "dao", "codex"]:
		Nav.go(id)
		assert_eq(_dots(shell), 0, id + " shows a dot with nothing to claim")
	for kind: String in ["gifts", "mandates", "building", "profile", "pills"]:
		var sheet: LiveSheet = Nav.sheet(kind, Stage.sheet_arg(kind))
		assert_eq(_dots(sheet.body.get_parent()), 0, kind)
		Nav.close_all()


func test_goals_lead_somewhere() -> void:
	_enter()
	for group: String in Claims.GROUPS:
		assert_true(Nav.GROUP_HOME.has(group), group)
	for kind: String in Nav.GOALS:
		var where: String = Nav.GOALS[kind]
		assert_true(Nav.PAGES.has(where) or Nav.SHEETS.has(where), kind)
	Nav.follow({"kind": "claim", "id": "gifts"})
	assert_eq(SheetHost.main.top_tag(), "gifts")
	Nav.follow({"kind": "build", "id": ""})
	assert_eq(_page(), "cave")


func test_duel_back_pauses_and_result_returns() -> void:
	_enter()
	Nav.fight("dew_hare")
	var view: Control = shell.get("overlay")
	_lint(view, "duel")
	_back()
	assert_true(Game.combat_paused)
	_back()
	assert_false(Game.combat_paused)
	Game.combat.state.outcome = "victory"
	view.set("_over", true)
	DuelCards.result("victory", {})
	_back()
	_back()
	CeremonyDirector.main.advance()
	assert_null(shell.get("overlay"))
	assert_null(Game.combat)


func test_trial_runs_to_its_ceremony() -> void:
	_enter()
	Stage.gate(s)
	assert_true(Game.start_tribulation({}).ok)
	shell.call("trial")
	assert_true(Game.combat_paused)
	CeremonyDirector.main.finish()
	CeremonyDirector.main.advance()
	assert_false(Game.combat_paused)
	var view: Control = shell.get("overlay")
	for act: int in [1, 2, 3]:
		Game.tribulation.state.act = act
		view.call("_refresh")
		_lint(view, "trial %d" % act)
		_back()
		assert_eq(shell.get("overlay"), view)
	Game.tribulation.state.outcome = "ascend"
	shell.call("trial_over")
	assert_eq(s.realm_id, "core_formation")
	assert_true(CeremonyDirector.main.busy())


func test_event_choices_show_consequences() -> void:
	_enter()
	Nav.event("mei_herbs", "res://data/events/mei_herbs.dialogue")
	var view: Control = shell.get("overlay")
	await wait_process_frames(2)
	_lint(view, "event")
	_back()
	assert_eq(shell.get("overlay"), view)
	var choice: FeelButton = (view.get("_choices") as Control).get_child(0)
	assert_eq(choice.find_children("*", "HFlowContainer", true, false)[0].get_child_count(), 3)
	choice.acted.emit()
	await wait_process_frames(2)
	_back()
	await wait_process_frames(2)
	assert_null(shell.get("overlay"))
	assert_true(s.completed_events.has("mei_herbs"))


func test_realm_run_pages() -> void:
	_enter()
	Stage.late(s)
	Nav.go("realm")
	Stage.send("realm_start", {"tier": 1, "seed": 42})
	for kind: String in ["combat", "rest", "treasure", "merchant", "event"]:
		s.realm_run["nodes"][0]["kind"] = kind
		shell.call("refresh")
		_lint(shell.get("page"), "realm " + kind)
	Stage.send("realm_event", {"choice": "insight"})
	shell.call("refresh")
	_lint(shell.get("page"), "realm offer")
	Stage.send("realm_abandon")
	shell.call("refresh")
	_lint(shell.get("page"), "realm summary")


func test_interrupted_realm_duel_resumes_paused() -> void:
	_enter()
	Stage.late(s)
	Nav.go("realm")
	Stage.send("realm_start", {"tier": 1, "seed": 42})
	s.realm_run["nodes"][0] = {"kind": "boss", "enemy_id": "jade_abyss_warden", "done": false}
	Stage.send("realm_enter")
	Nav.fight(s.pending_fight)
	for _i: int in 20:
		Game.combat.tick()
	Game.combat_auto = true
	assert_true(Save.write_state(Game.snapshot()))
	Game.combat = null
	Game.sim.load_state(Save.load_state())
	s = Game.sim.state
	shell.call("enter")
	CeremonyDirector.main.clear()
	assert_eq(_page(), "realm")
	(shell.get("page") as Control).call("_enter")
	await wait_process_frames(2)
	assert_eq(Game.combat.state.tick, 20)
	assert_true(Game.combat_auto)
	assert_true(Game.combat_paused)
	assert_eq(SheetHost.main.top_tag(), "pause")
	_back()
	assert_false(Game.combat_paused)
	Game.combat.state.outcome = "victory"
	await wait_process_frames(2)
	assert_false(s.realm_run.has("duel"))
	Game.combat_auto = false
