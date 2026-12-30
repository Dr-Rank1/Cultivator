extends GutTest

const CUES: Array[String] = [
	"tap",
	"back",
	"toggle",
	"sheet_open",
	"sheet_close",
	"claim",
	"deny",
	"tick",
	"level_up",
	"rare_reveal",
	"breakthrough_hit",
	"tribulation_gong",
]

var _host: Control


func before_each() -> void:
	_host = Control.new()
	add_child_autofree(_host)
	Settings.reduced_motion = false


func after_each() -> void:
	Settings.reduced_motion = false
	Engine.time_scale = 1.0
	Feel.clear_toasts()


func test_every_cue_exists() -> void:
	var cues: Dictionary = (
		JSON.parse_string(FileAccess.get_file_as_string("res://data/audio.json"))["cues"]
	)
	for cue: String in CUES:
		assert_true(ResourceLoader.exists(str(cues.get(cue, ""))), cue)
	for tier: String in Tokens.tiers():
		assert_true(ResourceLoader.exists(str(cues.get("rare_" + tier, ""))), tier)


func test_press_answers_and_blocked_press_explains() -> void:
	var hits: Array[int] = []
	var button: FeelButton = Kit.button("Go", func() -> void: hits.append(1))
	_host.add_child(button)
	button.button_down.emit()
	assert_true(button.offset_transform_enabled)
	button.pressed.emit()
	assert_eq(Feel.last_cue, "tap")
	button.block("Not yet")
	button.pressed.emit()
	assert_eq(Feel.last_cue, "deny")
	assert_eq(hits.size(), 1)


func test_reduced_motion_fades_and_keeps_sound() -> void:
	Settings.reduced_motion = true
	var label: Label = Kit.label("")
	_host.add_child(label)
	Feel.count_up(label, 0, 50)
	assert_eq(label.text, "50")
	Feel.claim(label)
	assert_eq(Feel.last_cue, "claim")
	assert_eq(label.offset_transform_scale, Vector2.ONE)
	Feel.hit_stop(80)
	assert_eq(Engine.time_scale, 1.0)


func test_particles_stay_under_the_cap() -> void:
	var was: String = Settings.quality
	Settings.quality = "high"
	for _i: int in 10:
		Feel.burst(Vector2.ZERO, Color.WHITE, 60)
	assert_lte(Feel.live_particles(), 150)
	assert_gt(Feel.live_particles(), 0)
	Settings.quality = was


func test_toasts_show_two_at_most() -> void:
	var host: ToastHost = ToastHost.new()
	_host.add_child(host)
	for i: int in 5:
		host.push("note %d" % i)
	assert_eq(host.get_child_count(), 2)


func test_sheets_stack_and_close() -> void:
	var host: SheetHost = SheetHost.new()
	_host.add_child(host)
	host.open("One", "one")
	host.open("Two", "two")
	assert_eq(host.top_tag(), "two")
	host.close()
	assert_eq(host.top_tag(), "one")
	host.close()
	assert_false(host.is_open())


func test_every_recipe_runs() -> void:
	var a: Label = Kit.label("a")
	var b: Label = Kit.label("b")
	_host.add_child(a)
	_host.add_child(b)
	Feel.shake_target = _host
	Feel.hover_focus(a)
	Feel.pop_in(a)
	Feel.pop_out(a)
	Feel.success(a)
	Feel.deny(a)
	Feel.reward_burst(Vector2.ZERO, "heaven")
	Feel.count_up(a, 0, 100)
	Feel.fly_currency(a, b, "stones", 3)
	Feel.toast("hi")
	Feel.shake()
	Feel.flash(Color.WHITE)
	assert_gt(Feel.ceremony_beat("impact"), 0.0)
	OS.delay_msec(120)
	await get_tree().process_frame
	await get_tree().process_frame
	assert_eq(Engine.time_scale, 1.0)
