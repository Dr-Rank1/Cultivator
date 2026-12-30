extends GutTest

var _db: ContentDB
var _sim: GameSim


func before_all() -> void:
	_db = ContentDB.new()
	_db.load_from_dir()


func before_each() -> void:
	_sim = GameSim.new(SimRng.new(1), ManualClock.new(), _db)
	_sim.prepare_new_life()
	_sim.apply_command(SimCommand.new("set_name", {"name": "Lin"}))
	_sim.apply_command(SimCommand.new("choose_origin", {"origin_id": "orphan"}))
	_sim.apply_command(SimCommand.new("begin_life"))


func _has(ach_id: String) -> bool:
	Achievements.evaluate(_sim.state, _db)
	return bool(_sim.state.achievements.get(ach_id, false))


func test_brewing_and_healing() -> void:
	assert_false(_has("alchemy_unlock"))
	_sim.state.realm_id = "qi_condensation"
	assert_true(_has("alchemy_unlock"))
	for i: int in 5:
		_sim.state.furnace_recipe = "qi_pill"
		_sim.state.furnace_left_s = 1.0
		AlchemyFlow.tick(_sim.state, _db, 2.0)
		assert_true(_has("first_pill"))
		assert_eq(_has("five_pills"), i == 4)
	ItemBag.add(_sim.state, _db, "heal_pill", 2.0)
	AlchemyFlow.use_pill(_sim.state, _db, SimRng.new(1), "heal_pill")
	assert_false(_has("injury_healed"))
	_sim.state.injured = true
	AlchemyFlow.use_pill(_sim.state, _db, SimRng.new(1), "heal_pill")
	assert_true(_has("injury_healed"))


func test_seclusion_rival_and_boss() -> void:
	_sim.state.seclusion_remaining = 2.0
	_sim.advance(1.0)
	assert_false(_has("seclusion_done"))
	_sim.advance(2.0)
	assert_true(_has("seclusion_done"))
	_sim.state.pending_rival = true
	_sim.apply_command(SimCommand.new("finish_fight", {"victory": true}))
	assert_true(_has("rival_win"))
	_sim.state.pending_node = "woods_boss"
	_sim.state.pending_fight = "mist_sovereign"
	_sim.apply_command(SimCommand.new("finish_fight", {"victory": true}))
	assert_true(_has("boss_kill"))


func test_tutorial_can_finish_and_hints_show_once() -> void:
	assert_eq(TutorialFlow.due_hint(_sim.state, _db), "")
	_sim.state.tutorial_step = 5
	WorldFlow._gather(_sim.state, _db, SimRng.new(1), "", 1.0)
	assert_eq(TutorialFlow.current_key(_sim.state, _db), "tut.rain")
	TutorialFlow.advance(_sim.state, _db, "rain")
	assert_eq(TutorialFlow.due_hint(_sim.state, _db), "wander")
	_sim.apply_command(SimCommand.new("hint_take", {"hint_id": "wander"}))
	assert_true(_has("hint_seen"))
	assert_eq(TutorialFlow.due_hint(_sim.state, _db), "")
	_sim.state.realm_id = "foundation"
	assert_eq(TutorialFlow.due_hint(_sim.state, _db), "cave")


func test_mandate_progress() -> void:
	_sim.state.mandates = {"day": "1", "ids": ["breathe_five"], "progress": {}, "claimed": {}}
	Mandates.note(_sim.state, "breath", 2.0)
	var info: Dictionary = Mandates.progress(_sim.state, _db, "breathe_five")
	assert_eq(info["done"], 2.0)
	assert_false(info["ready"])
	Mandates.note(_sim.state, "breath", 3.0)
	assert_true(Mandates.progress(_sim.state, _db, "breathe_five")["ready"])
	Mandates.claim(_sim.state, _db, "breathe_five")
	assert_true(Mandates.progress(_sim.state, _db, "breathe_five")["claimed"])


func test_brush_frames_and_plain_credits() -> void:
	var theme: Theme = InkTheme.make_theme()
	assert_true(theme.get_stylebox("normal", "Button") is StyleBoxTexture)
	assert_true(theme.get_stylebox("fill", "ProgressBar") is StyleBoxTexture)
	var text: String = CreditsText.plain(FileAccess.get_file_as_string("res://CREDITS.md"))
	assert_false(text.contains("|"))
	assert_false(text.contains("## "))
	assert_string_contains(text, "CC BY 3.0")
	assert_string_contains(text, "Lorc")
