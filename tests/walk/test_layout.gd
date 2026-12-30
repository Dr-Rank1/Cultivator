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


func test_lists_open_with_a_crest() -> void:
	for kind: String in ["titles", "pills", "regions", "achievements", "settings", "credits"]:
		var sheet: LiveSheet = Nav.sheet(kind, "")
		assert_eq(str(sheet.body.get_child(0).name), "Crest", kind)
		Nav.close_all()
	for id: String in ["techniques", "training"]:
		Nav.go(id)
		await wait_process_frames(2)
		var crest: Control = (shell.get("page") as Control).find_child("Crest", true, false)
		assert_not_null(crest, id)
		assert_lte(crest.get_global_rect().end.x, 1080.0, id)
	Nav.go("cultivate")


func test_choosing_a_foe_changes_the_spar() -> void:
	Nav.go("training")
	var page: Page = shell.get("page")
	var other: String = WorldInfo.sparring(Game.content, s.realm_id)[1]
	var row: RewardRow = page.get("_rows")[other]
	(row.body.get_child(1) as FeelButton).acted.emit()
	assert_eq(row.theme_type_variation, &"RowCardOn")
	assert_string_contains((page.get("_go") as FeelButton).text, tr("enemy." + other))
	Nav.go("cultivate")


func test_rebuilt_numbers_count() -> void:
	Nav.go("bag")
	var page: Page = shell.get("page")
	var before: float = ItemBag.count(s, "herbs")
	ItemBag.add(s, Game.content, "herbs", 20.0)
	page.refresh()
	var moving: Label = null
	for node: Node in page.find_children("*", "Label", true, false):
		if node.has_meta("count"):
			moving = node
	assert_not_null(moving, "the stack of %s did not count" % before)
	await wait_seconds(Tokens.t("count") + 0.3)
	if moving != null:
		assert_eq(moving.text, Kit.num(ItemBag.count(s, "herbs")))
	Nav.go("cultivate")


func test_realm_crest_fills_a_tall_screen() -> void:
	var keep: String = s.realm_id
	s.realm_id = "core_formation"
	_view.size = Vector2i(1080, 2400)
	Nav.go("realm")
	await wait_process_frames(6)
	var page: Page = shell.get("page")
	var crest: Control = page.find_child("Crest", true, false)
	var col: Control = crest.get_parent()
	var last: Control = col.get_child(col.get_child_count() - 1)
	assert_lt(page.foot.get_global_rect().position.y - last.get_global_rect().end.y, 40.0)
	assert_gt(crest.size.y, crest.custom_minimum_size.y)
	Nav.go("cultivate")
	_view.size = Vector2i(1080, 1920)
	s.realm_id = keep


func test_puppet_crest_follows_the_order() -> void:
	var keep: String = s.realm_id
	s.realm_id = "nascent_soul"
	s.lifespan_years = 3000.0
	var sheet: LiveSheet = Nav.sheet("puppet", "")
	assert_true(Nav.send("set_puppet", {"order": "hunt", "region": "misty_woods"}).ok)
	var crest: Control = sheet.body.get_child(0)
	var said: String = ""
	for node: Node in crest.find_children("*", "Label", true, false):
		said += (node as Label).text
	assert_string_contains(said, Look.named(Game.content.regions, "misty_woods"))
	Nav.close_all()
	s.realm_id = keep


func _counting(root: Node) -> Label:
	for node: Node in root.find_children("*", "Label", true, false):
		if node.has_meta("count"):
			return node
	return null


func test_forge_stats_count_after_the_ceremony() -> void:
	var uid: String = Stage.sheet_arg("forge")
	var inst: Dictionary = ArtifactFlow.find(s, uid)
	var sheet: LiveSheet = Nav.sheet("forge", uid)
	var stats: Dictionary = GearAdvice.stats(Game.content, inst)
	var stat: String = stats.keys()[0]
	var old: String = Look.stat_text(stat, stats[stat])
	assert_true(Nav.send("upgrade_artifact", {"uid": uid}).ok)
	CeremonyDirector.main.clear()
	CeremonyDirector.main.hold(false)
	Nav.celebrate({"kind": "loot", "title": "x", "items": {"herbs": 1}, "tier": "mortal"})
	await wait_process_frames(4)
	assert_null(_counting(sheet.body), "counted behind the ceremony")
	var texts: Array = []
	for node: Node in sheet.body.find_children("*", "Label", true, false):
		texts.append((node as Label).text)
	assert_has(texts, old)
	CeremonyDirector.main.hold(true)
	CeremonyDirector.main.call("_end")
	await wait_process_frames(2)
	var moving: Label = _counting(sheet.body)
	assert_not_null(moving)
	await wait_seconds(Tokens.t("count") + 0.3)
	stats = GearAdvice.stats(Game.content, inst)
	if moving != null:
		assert_eq(moving.text, Look.stat_text(stat, stats[stat]))
	Nav.close_all()
	CeremonyDirector.main.clear()


func test_codex_total_counts_between_visits() -> void:
	Nav.go("codex", "enemies")
	await wait_process_frames(2)
	assert_null(_counting(shell.get("page")))
	Nav.go("cultivate")
	var ids: Array = Codex.entries(Game.content, "enemies")
	for i: int in 5:
		s.bestiary[str(ids[ids.size() - 1 - i])] = true
	Nav.go("codex", "enemies")
	await wait_process_frames(3)
	var moving: Label = _counting(shell.get("page"))
	assert_not_null(moving)
	await wait_seconds(Tokens.t("count") + 0.3)
	if moving != null:
		assert_eq(moving.text, Crest.of(Codex.count(s, Game.content, "enemies"), ids.size()))
	Nav.go("cultivate")


func test_tall_screens_grow_the_cave_and_sect_crest() -> void:
	var sizes: Array[float] = []
	for height: int in [1920, 2400]:
		_view.size = Vector2i(1080, height)
		Nav.go("cave")
		await wait_process_frames(6)
		var spots: Dictionary = (shell.get("page") as Page).get("_spots")
		var left: Rect2 = (spots["library"] as Control).get_global_rect()
		var right: Rect2 = (spots["alchemy_furnace"] as Control).get_global_rect()
		assert_false(left.intersects(right))
		sizes.append(left.size.y)
		Nav.go("sect")
		await wait_process_frames(6)
		var crest: Control = (shell.get("page") as Page).find_child("Crest", true, false)
		sizes.append((crest.get_child(-1) as Control).size.y)
		Nav.go("cultivate")
	_view.size = Vector2i(1080, 1920)
	assert_gt(sizes[2], sizes[0])
	assert_gt(sizes[3], sizes[1])
