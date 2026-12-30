extends Control

## One button per Feel recipe. Pass `-- auto` to fire them all and print frame times.

const RECIPES: Array[String] = [
	"press",
	"hover_focus",
	"pop_in",
	"pop_out",
	"success",
	"deny",
	"claim",
	"reward_burst",
	"count_up",
	"fly_currency",
	"toast",
	"shake",
	"hit_stop",
	"flash",
	"ceremony_beat",
]

var _stage: Control
var _target: RarityFrame
var _coins: CurrencyChip
var _count: Label
var _frames: Array[float] = []
var _timing: bool = false


func _ready() -> void:
	var back: ColorRect = ColorRect.new()
	back.color = Tokens.c("ink-night")
	add_child(Kit.fill(back))
	_coins = CurrencyChip.new("stones")
	_coins.show_value(100)
	_coins.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_target = RarityFrame.new("heaven", Kit.icon("weapon"), 240)
	_count = Kit.label("0", "LabelCeremony", true)
	_stage = Kit.col([_coins, Kit.spacer(200), _target, _count], 32)
	var grid: GridContainer = Kit.grid(3)
	for recipe: String in RECIPES:
		var button: FeelButton = Kit.button(recipe, fire.bind(recipe))
		button.add_theme_font_size_override("font_size", 26)
		button.custom_minimum_size.x = 320
		grid.add_child(button)
	var calm: FeelButton = Kit.filter("reduced motion", Settings.reduced_motion, Callable())
	calm.acted.connect(
		func() -> void:
			Settings.reduced_motion = not Settings.reduced_motion
			calm.select(Settings.reduced_motion)
	)
	add_child(Kit.fill(Kit.pad(Kit.col([_stage, Kit.spacer(), calm, grid], 24), 32, 320, 64)))
	Feel.shake_target = _stage
	if OS.get_cmdline_user_args().has("auto"):
		run_all.call_deferred()


func run_all() -> void:
	_timing = true
	for recipe: String in RECIPES:
		fire(recipe)
		await get_tree().create_timer(0.9, true, false, true).timeout
	_timing = false
	_frames.sort()
	var total: float = 0.0
	for f: float in _frames:
		total += f
	print(
		(
			"FEEL frames=%d avg_ms=%.1f p95_ms=%.1f"
			% [
				_frames.size(),
				1000 * total / _frames.size(),
				1000 * _frames[int(_frames.size() * 0.95)]
			]
		)
	)
	if OS.get_cmdline_user_args().has("auto"):
		get_tree().quit()


func _process(delta: float) -> void:
	if _timing:
		_frames.append(delta)


func fire(recipe: String) -> void:
	_target.modulate.a = 1.0
	match recipe:
		"press":
			Feel.press(_target)
			get_tree().create_timer(0.2).timeout.connect(Feel.press.bind(_target, false))
		"hover_focus":
			Feel.hover_focus(_target)
		"reward_burst":
			Feel.reward_burst(_target.get_global_rect().get_center(), "heaven")
		"count_up":
			Feel.count_up(_count, 0, 2400)
		"fly_currency":
			Feel.fly_currency(_target, _coins, "stones", 8)
			_coins.show_value(_coins.value + 250)
		"toast":
			Feel.toast(tr("ui.toast_loot"), "loot")
		"shake":
			Feel.shake(20)
		"hit_stop":
			Feel.hit_stop(100)
		"flash":
			Feel.flash(Tokens.c("gold", 0.5))
		"ceremony_beat":
			Feel.ceremony_beat("impact")
		_:
			Feel.call(recipe, _target)
