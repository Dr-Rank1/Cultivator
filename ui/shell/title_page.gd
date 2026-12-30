extends Control

## Loading stroke, then the title over nine heavens.

var _menu: VBoxContainer
var _load: VBoxContainer
var _stroke: ProgressBarFancy
var _crane: TextureRect
var _mist: Array[TextureRect] = []
var _time: float = 0.0
var _ready_now: bool = false


func _ready() -> void:
	Kit.fill(self)
	add_child(Ui.cover(Look.night("azure_peaks")))
	var sky: TextureRect = Ui.cover(Look.night("stars"))
	sky.anchor_bottom = 0.5
	add_child(sky)
	var near: TextureRect = Ui.cover(Look.night("azure_peaks_near"))
	near.anchor_top = 0.45
	add_child(near)
	for i: int in 3:
		var band: TextureRect = Kit.picture(Kit.tex("mist"))
		band.stretch_mode = TextureRect.STRETCH_SCALE
		band.self_modulate = Tokens.c("text-light", 0.3)
		band.offset_transform_enabled = true
		add_child(Kit.pin(band, Vector2(0.5, 0.5 + 0.12 * i), Vector2(1600, 360)))
		_mist.append(band)
	_crane = Kit.glyph("seal_crane", 0, Tokens.c("text-light", 0.8))
	add_child(Kit.pin(_crane, Vector2(0.2, 0.6), Vector2(90, 90)))
	add_child(Ui.fade(Tokens.c("ink-night"), 0.5, 0.85))
	var base: ColorRect = Ui.veil(Tokens.c("ink-night"))
	base.anchor_top = 0.85
	add_child(base)
	var logo: Control = Ui.area(Look.tune("title_logo"))
	var mid: Vector2 = Vector2(0.5, 0.66)
	logo.add_child(Kit.pin(Kit.glow(Tokens.c("jade", 0.5)), mid, Vector2(1000, 1000)))
	var orbit: Control = Ui.area()
	orbit.draw.connect(_draw_heavens.bind(orbit))
	logo.add_child(Kit.pin(orbit, mid, Vector2(900, 900)))
	logo.add_child(Kit.pin(Kit.picture(Kit.art("moon")), mid, Vector2(340, 340)))
	logo.add_child(
		Kit.pin(Ui.brush(Look.glyph("title"), 260, Tokens.c("ink-night")), mid, Vector2(340, 340))
	)
	var title: Label = Kit.label(tr("ui.title"), "LabelCeremony", true)
	title.add_theme_color_override("font_outline_color", Tokens.c("ink-night"))
	title.add_theme_constant_override("outline_size", 16)
	var head: HBoxContainer = Kit.row(
		[Ui.expand(title), SealStamp.new(Look.glyph("rise"), "red", 96)]
	)
	_menu = Kit.col([], 24)
	_menu.custom_minimum_size.y = 400
	_build_menu()
	_stroke = Ui.bar("BarGold", 0.0)
	var tip: int = 1 + int(Time.get_unix_time_from_system()) % int(Look.tune("tips"))
	_load = Kit.col([Ui.note(tr("tip.%d" % tip), true), _stroke], 24)
	_load.custom_minimum_size.y = 400
	_load.alignment = BoxContainer.ALIGNMENT_CENTER
	_menu.visible = false
	var version: Label = Kit.label(
		"%s %s" % [tr("ui.version"), Game.version_text], "LabelCaption", true
	)
	head.name = "Head"
	var column: VBoxContainer = Kit.col(
		[logo, head, Kit.spacer(), Kit.pad(Kit.col([_load, _menu]), 80), Kit.spacer(48), version]
	)
	add_child(Kit.fill(Kit.pad(column, 64, 64, 48)))
	_warm()


func _build_menu() -> void:
	var alive: bool = Game.sim.state.life_started
	if alive:
		_menu.add_child(Ui.primary(tr("ui.continue"), Nav.call_shell.bind("enter", null)))
		_menu.add_child(Ui.button(tr("ui.new_life_btn"), _fresh))
	else:
		_menu.add_child(Ui.primary(tr("ui.begin_short"), Nav.call_shell.bind("enter", null)))
	_menu.add_child(Ui.button(tr("ui.settings"), Nav.sheet.bind("settings", "")))
	if Save.store.last_message_key == "error.save_recovered":
		_menu.add_child(Kit.chip(tr("ui.recovered"), "info", "Azure"))


func _warm() -> void:
	var tw: Tween = Ui.tween(self)
	tw.tween_method(func(v: float) -> void: _stroke.show_ratio(v, true), 0.0, 1.0, 0.6)
	tw.tween_callback(show_menu)


func show_menu() -> void:
	if _ready_now:
		return
	_ready_now = true
	_load.visible = false
	_menu.visible = true
	Feel.pop_in(_menu)


func _fresh() -> void:
	Nav.confirm(
		tr("ui.new_life_btn"),
		tr("ui.new_life_warn"),
		tr("ui.new_life_btn"),
		func() -> void:
			Save.delete_save()
			GameSession.begin_fresh()
			Nav.call_shell("reset")
	)


func back() -> void:
	ShellFlow.leave(self)


func _draw_heavens(orbit: Control) -> void:
	var mid: Vector2 = orbit.size * 0.5
	for i: int in 9:
		var a: float = PI * 0.9 + PI * 1.2 * float(i) / 8.0
		var at: Vector2 = mid + Vector2.from_angle(a) * 380.0
		orbit.draw_texture_rect(
			Kit.tex("glow"), Rect2(at - Vector2(60, 60), Vector2(120, 120)), false, Tokens.c("gold")
		)
		orbit.draw_circle(at, 12.0, Tokens.c("gold"))


func _process(delta: float) -> void:
	if Settings.reduced_motion or Tokens.budget("layers") <= 0:
		return
	_time += delta
	for i: int in _mist.size():
		_mist[i].offset_transform_position.x = sin(_time * (0.15 + 0.05 * i) + i) * 200.0
	_crane.offset_transform_enabled = true
	_crane.offset_transform_position = Vector2(
		fmod(_time * 40.0, 1300.0) - 300.0, sin(_time) * 16.0
	)
