extends GutTest

const Stage: GDScript = preload("res://tests/ui_stage.gd")
const UiLint: GDScript = preload("res://tests/ui_lint.gd")

var director: CeremonyDirector
var _store: SaveStore
var _sim: GameSim


func before_all() -> void:
	_store = Save.store
	_sim = Game.sim
	Save.store = SaveStore.new(MemorySaveFs.new(), "user://test_ui")
	GameSession.begin_fresh()
	Stage.mid(Stage.begin())


func after_all() -> void:
	Game.sim = _sim
	Save.store = _store


func before_each() -> void:
	director = CeremonyDirector.new()
	add_child_autofree(director)
	director.set_process(false)


func after_each() -> void:
	director.clear()
	Engine.time_scale = 1.0
	Settings.reduced_motion = false


func _live() -> int:
	var n: int = 0
	for child: Node in director.get_children():
		if child is CeremonyStage and not child.is_queued_for_deletion():
			n += 1
	return n


func _run_out() -> void:
	for _i: int in 200:
		if not director.busy():
			return
		assert_eq(_live(), 1)
		if director.beat == "reward":
			director.finish()
		director._process(0.25)


func test_queue_never_overlaps() -> void:
	var order: Array[String] = []
	director.finished.connect(func(kind: String) -> void: order.append(kind))
	var specs: Dictionary = Stage.ceremonies()
	for id: String in ["minor", "major", "loot_heaven", "achievement"]:
		director.play(specs[id])
		assert_eq(_live(), 1)
	director.play_first(specs["intro"])
	_run_out()
	assert_eq(order, ["minor", "intro", "major", "loot", "achievement"] as Array[String])
	assert_eq(_live(), 0)


func test_skip_always_reaches_the_reward() -> void:
	var specs: Dictionary = Stage.ceremonies()
	for id: String in specs:
		director.play(specs[id])
		director.skip()
		assert_eq(director.beat, "reward", id)
		var stage: CeremonyStage = director.current
		assert_eq(stage.title.modulate.a, 1.0, id)
		assert_eq(stage.rewards.modulate.a, 1.0, id)
		if stage.action != null:
			assert_eq(stage.action.mouse_filter, Control.MOUSE_FILTER_STOP, id)
		var found: Array[String] = UiLint.check(stage)
		assert_eq(found.size(), 0, id + "\n".join(found))
		director.finish()
		director.advance()
		assert_false(director.busy(), id)


func test_skip_from_every_beat_and_reduced_motion() -> void:
	Settings.reduced_motion = true
	for steps: int in 3:
		director.play(Stage.ceremonies()["major"])
		for _i: int in steps:
			director.advance()
		director.skip()
		assert_eq(director.beat, "reward")
		director.clear()


func test_no_ceremony_stalls_before_the_reward() -> void:
	director.play(Stage.ceremonies()["victory"])
	for _i: int in 40:
		director._process(0.25)
	assert_eq(director.beat, "reward")


func test_hold_and_done_and_merged_ranks() -> void:
	var calls: Array[int] = []
	director.hold(true)
	director.play({"kind": "rank", "from": 9, "done": func() -> void: calls.append(1)})
	director.play({"kind": "rank", "from": 7, "done": func() -> void: calls.append(2)})
	assert_false(director.busy())
	director.hold(false)
	assert_eq(int(director.current.spec["from"]), 9)
	_run_out()
	assert_eq(calls, [2] as Array[int])


func test_plain_reveals_have_their_own_dressing() -> void:
	director.play(Stage.ceremonies()["loot_mortal"])
	assert_not_null(director.current.hero.get_node_or_null("InkCircle"))
	director.clear()
	var spec: Dictionary = Moments.duel("victory", {}, Callable(), "dew_hare")
	spec.erase("done")
	director.play(spec)
	director.skip()
	assert_eq((director.current.figure as TextureRect).texture, Kit.art("victory"))
	assert_string_contains(director.current.sub.text, tr("enemy.dew_hare"))
	assert_eq((UiLint.check(director.current) as Array).size(), 0)
