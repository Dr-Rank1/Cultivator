extends Control

## Full-screen tribulation in three acts.

var sim: TribulationSim
var _act: Label
var _voice: Label
var _shield: ProgressBarFancy
var _hint: Label
var _lanes: HBoxContainer
var _heart: VBoxContainer
var _absorb: VBoxContainer
var _dial: Control
var _hold: FeelButton
var _call: Label
var _seen_act: int = 0
var _seen_wave: int = 0
var _seen_heart: int = -1
var _last: Array[int] = []
var _over: bool = false
var _fill: float = 0.0


func _ready() -> void:
	Kit.fill(self)
	sim = Game.tribulation
	add_child(Ui.cover(Look.night("tribulation")))
	add_child(Ui.veil(Tokens.c("ink-night", 0.45)))
	var col: VBoxContainer = Kit.col([], 24)
	var safe: MarginContainer = Kit.pad(Kit.pad(col, 32, 32, 48))
	add_child(Kit.fill(safe))
	ShellFlow.inset(self, safe)
	_act = Kit.label("", "LabelTitle", true)
	_voice = Ui.note("", true)
	_shield = Ui.bar("BarGold", sim.state.shield, 40)
	col.add_child(
		Kit.panel(
			"PanelLacquer",
			Kit.col([_act, _voice, Kit.row([Kit.glyph("guard", 48, Tokens.c("gold")), _shield])])
		)
	)
	_call = Kit.label("", "LabelHeading", true)
	_call.custom_minimum_size.y = 64
	col.add_child(_call)
	_lanes = Kit.row([], 16)
	_lanes.size_flags_vertical = Control.SIZE_EXPAND_FILL
	for i: int in 3:
		_lanes.add_child(TrialLane.new(i))
	col.add_child(_lanes)
	_heart = Kit.col([], 24)
	_heart.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_heart.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_child(_heart)
	_dial = Ui.area()
	_dial.draw.connect(_paint_dial)
	_hold = Ui.primary(tr("ui.hold_absorb"), Callable())
	_hold.custom_minimum_size.y = 200
	_hold.button_down.connect(func() -> void: Game.send_tribulation("absorb_hold"))
	_hold.button_up.connect(_release)
	_absorb = Kit.col([_dial, Kit.pad(_hold, 80)], 32)
	_absorb.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_child(_absorb)
	_hint = Kit.label("", "LabelBody", true)
	col.add_child(Kit.panel("RowCard", _hint))
	_seen_wave = sim.state.wave_index
	_refresh()
	_intro()


func _exit_tree() -> void:
	Game.combat_paused = false


func _intro() -> void:
	var director: CeremonyDirector = CeremonyDirector.main
	if director == null:
		return
	Game.combat_paused = true
	var spec: Dictionary = Moments.intro(sim.state.realm_id)
	spec["done"] = func() -> void:
		Game.combat_paused = false
		if is_instance_valid(director):
			director.held = true
	director.play_first(spec)
	director.hold(false)


func _process(delta: float) -> void:
	if _over or Game.tribulation == null:
		return
	_fill = lerpf(_fill, TrialInfo.absorb(sim), 1.0 - exp(-14.0 * delta))
	_refresh()
	if _absorb.visible:
		_dial.queue_redraw()


func _refresh() -> void:
	var s: TribulationState = sim.state
	_shield.show_ratio(s.shield)
	if s.wave_index != _seen_wave:
		_seen_wave = s.wave_index
		for i: int in _last:
			(_lanes.get_child(i) as TrialLane).strike(s.last_wave_ok)
		Feel.thunder()
		Feel.cue("thunder")
		Feel.shake(8.0 if s.last_wave_ok else 20.0)
		if not s.last_wave_ok:
			Feel.flash(Tokens.c("cinnabar", 0.3))
		elif s.near_miss:
			CeremonyLooks.shockwave(self, size * Vector2(0.5, 0.75))
		_say(
			tr("ui.guarded" if s.last_wave_ok else "ui.struck"),
			"jade" if s.last_wave_ok else "cinnabar-text"
		)
	_last = s.struck_lanes.duplicate()
	if s.outcome != "ongoing":
		_finish()
		return
	if s.act != _seen_act:
		_enter(s)
	match s.act:
		1:
			Ui.set_text(
				_act, Kit.tr_f("ui.wave_n", [Kit.num(TrialInfo.wave(s)), Kit.num(s.waves_total)])
			)
		2:
			if s.heart_index != _seen_heart:
				_ask()
		3:
			_hold.say(tr("ui.release_absorb" if s.holding else "ui.hold_absorb"))


func _enter(s: TribulationState) -> void:
	if _seen_act != 0:
		Feel.crescendo()
		Feel.cue("tribulation_gong")
	_seen_act = s.act
	_lanes.visible = s.act == 1
	_heart.visible = s.act == 2
	_absorb.visible = s.act == 3
	var keys: Array = [
		["ui.act_thunder", "dao.awakening" if s.acts <= 1 else "dao.thunder", "ui.trial_hint"],
		["ui.act_heart", "dao.heart", "ui.heart_hint"],
		["ui.act_absorb", "dao.absorb", "ui.absorb_hint2"],
	][clampi(s.act - 1, 0, 2)]
	Ui.set_text(_act, tr(keys[0]))
	Ui.set_text(_voice, tr(keys[1]))
	Ui.set_text(_hint, tr(keys[2]))


func _say(text: String, tone: String) -> void:
	_call.text = text
	_call.add_theme_color_override("font_color", Tokens.c(tone))
	Feel.punch(_call, 1.3)


func _ask() -> void:
	_seen_heart = sim.state.heart_index
	Kit.clear(_heart)
	var seal: SealStamp = SealStamp.new(Look.glyph("demon"), "red", 220)
	var stage: Control = Ui.area(520)
	var mid: Vector2 = Vector2(0.5, 0.5)
	stage.add_child(Kit.pin(Kit.glow(Tokens.c("cinnabar", 0.7)), mid, Vector2(900, 900)))
	var runes: TextureRect = Kit.picture(Kit.tex("runes"))
	runes.self_modulate = Tokens.c("cinnabar-text", 0.6)
	stage.add_child(Kit.pin(runes, mid, Vector2(520, 520)))
	Ui.spin(runes, -30.0)
	stage.add_child(Kit.pin(seal, mid, Vector2(220, 220)))
	_heart.add_child(stage)
	seal.stamp()
	var prompt: String = tr(str(sim.current_heart().get("prompt_key", "heart.doubt")))
	_heart.add_child(
		Kit.panel("PanelScroll", Kit.pad(Kit.label(prompt, "LabelInkHeading", true), 0, 32, 32))
	)
	for row: Dictionary in TrialInfo.choices(sim):
		var glyph: String = "seal_sun" if int(row.get("karma_sign", 0)) > 0 else "seal_moon"
		var pick: FeelButton = Ui.button(
			tr(str(row.get("label_key", ""))), _choose.bind(str(row.get("id", ""))), glyph
		)
		pick.custom_minimum_size.y = 144
		_heart.add_child(pick)


func _choose(id: String) -> void:
	var result: SimResult = Game.send_tribulation("heart_choice", {"choice_id": id})
	if result.ok:
		var ok: bool = bool(result.data.get("ok", false))
		Feel.cue("claim" if ok else "deny")
		var said: String = "ui.heart_ok" if ok else "ui.heart_bad"
		if bool(result.data.get("steadied", false)):
			said = "ui.heart_steadied"
		_say(tr(said), "jade" if ok else "cinnabar-text")


func _release() -> void:
	if not sim.state.holding:
		Game.send_tribulation("absorb_hold")
	Game.send_tribulation("absorb_release")


func _paint_dial() -> void:
	var mid: Vector2 = _dial.size * 0.5
	var r: float = minf(_dial.size.x, _dial.size.y) * 0.28
	var grade: String = TrialInfo.absorb_grade(sim, Game.content)
	var tone: String = {"perfect": "gold", "good": "jade"}.get(grade, "azure-text")
	var g: float = r * 2.0
	_dial.draw_texture_rect(
		Kit.tex("glow"), Rect2(mid - Vector2(g, g), Vector2(g, g) * 2.0), false, Tokens.c(tone, 0.6)
	)
	_dial.draw_texture_rect(
		Kit.tex("runes"), Rect2(mid - Vector2(r, r), Vector2(r, r) * 2.0), false, Tokens.c(tone)
	)
	var body: float = r * 0.7
	_dial.draw_texture_rect(
		Kit.art("cultivator"), Rect2(mid - Vector2(body, body), Vector2(body, body) * 2.0), false
	)
	_dial.draw_arc(mid, r, 0, TAU, 72, Tokens.c("gold", 0.8), 8.0, true)
	var now: float = maxf(r * (2.6 - 1.6 * _fill), 10.0)
	_dial.draw_arc(mid, now, 0, TAU, 72, Tokens.c(tone), 16.0, true)


func _finish() -> void:
	_over = true
	var s: TribulationState = sim.state
	if s.absorb_grade != "":
		_say(tr("ui." + s.absorb_grade), "gold")
	if s.outcome == "ascend":
		CeremonyLooks.shockwave(self, size * 0.5)
		Feel.flash(Tokens.c("gold", 0.5))
	await get_tree().create_timer(1.0, true, false, true).timeout
	Nav.call_shell("trial_over")


func back() -> void:
	Feel.toast(tr("ui.no_retreat"), "info")
