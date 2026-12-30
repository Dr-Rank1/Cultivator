extends Page

## Cultivate: a living scene with one action.

var scene: HomeScene
var sitter: Sitter
var gauge: QiGauge
var action: FeelButton
var chest: FeelButton
var _side: Dictionary = {}
var _chips: VBoxContainer
var _rate: PanelContainer
var _grade: Label
var _mode: String = ""
var _idle: float = 0.0
var _chest_glow: TextureRect
var _bounce: Tween
var _nudge: Tween


func build() -> void:
	scene = HomeScene.new()
	Kit.fill(scene, 0)
	scene.offset_top = -420
	add_child(scene)
	move_child(scene, 0)
	sitter = Sitter.new()
	sitter.set_root(st().root_primary)
	var field: FeelButton = Kit.button("", _on_field, "ButtonBare")
	field.accessibility_name = tr("ui.breath")
	field.cue = ""
	sitter.add_child(Kit.fill(field))
	body.add_child(sitter)
	_grade = Kit.line("", "LabelTitle")
	_grade.add_theme_color_override("font_outline_color", Tokens.c("ink-night"))
	_grade.add_theme_constant_override("outline_size", 14)
	_grade.modulate.a = 0.0
	sitter.add_child(Kit.pin(_grade, Vector2(0.5, 0.0), Vector2(900, 100), Vector2(0, 60)))
	gauge = QiGauge.new()
	_rate = Kit.chip("", "cultivate", "Jade")
	_chips = Kit.col([], 8)
	_chips.alignment = BoxContainer.ALIGNMENT_CENTER
	var left: CenterContainer = Ui.center(_make_chest())
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var right: VBoxContainer = Kit.col([_rate, _chips], 8)
	right.alignment = BoxContainer.ALIGNMENT_CENTER
	right.custom_minimum_size.x = 300
	left.custom_minimum_size.x = 300
	body.add_child(Kit.row([left, gauge, right], 8))
	action = Ui.primary("", _on_action)
	body.add_child(Kit.pad(action, 100, 16, 16))
	var row: Array = []
	for entry: Array in [
		["seclusion", "seclusion", "ui.seclusion"],
		["pills", "pills", "ui.pills"],
		["techniques", "techniques", "ui.techniques"],
		["wander", "wander", "ui.wander"],
	]:
		var id: String = entry[0]
		var go: Callable = Nav.go.bind(id, "") if Nav.PAGES.has(id) else Nav.sheet.bind(id, "")
		var node: FeelButton = FeelButton.round_icon(entry[1], tr(entry[2]), go, 128)
		_side[id] = node
		row.append(node)
	body.add_child(Ui.shortcuts(row))
	gauge.show_qi(st().qi, Game.sim.stage_cost(), LifeInfo.qi_ratio(st(), db()), true)
	EventBus.sim_event.connect(_on_event)


func _exit_tree() -> void:
	if EventBus.sim_event.is_connected(_on_event):
		EventBus.sim_event.disconnect(_on_event)


func _make_chest() -> FeelButton:
	chest = Kit.button("", _on_chest, "ButtonBare")
	chest.accessibility_name = tr("ui.chest")
	chest.custom_minimum_size = Vector2(220, 220)
	_chest_glow = Kit.glow(Tokens.c("gold", 0.8))
	chest.add_child(Kit.fill(_chest_glow, -60))
	chest.mark = Kit.picture(Kit.art("chest"))
	chest.add_child(Kit.fill(chest.mark, 10))
	chest.dot = RedDot.new()
	Kit.pin(chest.dot, Vector2(1, 0), Vector2(48, 48), Vector2(-30, 40))
	chest.add_child(chest.dot)
	return chest


func signature() -> String:
	var s: GameState = st()
	return str(
		[
			s.realm_id,
			LifeInfo.home_action(s, db()),
			s.injured,
			s.seclusion_remaining > 0.0,
			s.wander_on
		]
	)


func fill() -> void:
	var s: GameState = st()
	scene.show_realm(s.realm_id)
	_mode = LifeInfo.home_action(s, db())
	var ready_now: bool = _mode in ["break", "trial"]
	scene.brighten(ready_now or _mode == "blocked")
	if ready_now:
		_breathe(false)
	_label_action()
	Kit.clear(_chips)
	if _mode == "blocked":
		var pill: String = LifeInfo.gate_pill(s, db())
		if pill != "":
			_chip(tr("ui.need_gate"), "pill", Nav.go.bind("alchemy", pill))
		else:
			_chip(tr("ui.heavens_short"), "lock", Nav.sheet.bind("heavens", ""))
	if s.injured:
		_chip(tr("ui.injured"), "injury", _heal)
	if s.seclusion_remaining > 0.0:
		_chips.add_child(Kit.chip(tr("ui.seclusion"), "seclusion", "Azure"))
	(_side["seclusion"] as FeelButton).block(Nav.lock("seclusion"), true)
	(_side["wander"] as FeelButton).select(s.wander_on)
	if _nudge != null:
		_nudge.kill()
		action.offset_transform_rotation = 0.0
	if ready_now and not Feel.calm():
		action.offset_transform_enabled = true
		_nudge = action.create_tween().set_loops()
		_nudge.tween_interval(1.6)
		for i: int in 4:
			_nudge.tween_property(
				action, "offset_transform_rotation", 0.015 * (1 - 2 * (i % 2)), 0.06
			)
		_nudge.tween_property(action, "offset_transform_rotation", 0.0, 0.06)


func _chip(text: String, glyph: String, go: Callable) -> void:
	var node: FeelButton = Kit.button(text, go, "ChipButton", glyph)
	node.add_theme_color_override("icon_normal_color", Tokens.c("cinnabar-text"))
	node.add_theme_color_override("font_color", Tokens.c("cinnabar-text"))
	node.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_chips.add_child(node)


func _label_action() -> void:
	match _mode:
		"break", "trial":
			action.say(tr("ui.breakthrough"))
		_:
			action.say(tr("ui.breath" if sitter.breathing else "ui.meditate"))


func pulse() -> void:
	var ratio: float = LifeInfo.qi_ratio(st(), db())
	gauge.show_qi(st().qi, Game.sim.stage_cost(), ratio)
	if sitter.breathing:
		sitter.phase = st().breath_phase
	if (ratio >= 1.0) != (_mode != "meditate"):
		Nav.refresh()


func tick() -> void:
	gauge.show_qi(st().qi, Game.sim.stage_cost(), LifeInfo.qi_ratio(st(), db()))
	Ui.set_text(_rate, Kit.tr_f("ui.per_s", Kit.num(snappedf(Game.sim.qi_per_second(), 0.1))))
	var held: int = Nav.dot("gifts") + (0 if Nav.welcome.is_empty() else 1)
	chest.set_dot(held)
	_chest_glow.visible = held > 0
	if held > 0 and _bounce == null and not Feel.calm():
		chest.mark.offset_transform_enabled = true
		_bounce = chest.mark.create_tween().set_loops()
		_bounce.tween_property(chest.mark, "offset_transform_position:y", -18.0, 0.25).set_ease(
			Tween.EASE_OUT
		)
		(
			_bounce
			. tween_property(chest.mark, "offset_transform_position:y", 0.0, 0.5)
			. set_trans(Tween.TRANS_BOUNCE)
			. set_ease(Tween.EASE_OUT)
		)
		_bounce.tween_interval(1.0)
	elif held == 0 and _bounce != null:
		_bounce.kill()
		_bounce = null
		chest.mark.offset_transform_position = Vector2.ZERO
	if sitter.breathing:
		_idle += 1.0
		if _idle > Look.tune("breath_idle"):
			_breathe(false)


func focus(target: String) -> void:
	if target == "goal:tribulation" and _mode == "trial":
		Nav.sheet("prep")
	elif target.begins_with("goal:"):
		Feel.punch(action, 1.1, 0.4)


func _breathe(on: bool) -> void:
	sitter.breathing = on
	sitter.phase = st().breath_phase
	_idle = 0.0
	Nav.call_shell("pace", on)
	_label_action()


func _on_field() -> void:
	if sitter.breathing:
		_tap()


func _on_action() -> void:
	match _mode:
		"break":
			Nav.send("breakthrough")
		"trial":
			Nav.sheet("prep")
		_:
			if sitter.breathing:
				_tap()
			else:
				_breathe(true)
				_say(tr("ui.breath_hint"), "text-light")


func _tap() -> void:
	_idle = 0.0
	Game.send(SimCommand.new("breath_tap"))


func _on_event(event: SimEvent) -> void:
	if event.kind != "breath_tap":
		return
	var grade: String = str(event.payload.get("grade", "miss"))
	sitter.ripple(grade)
	var text: String = tr("ui." + grade)
	if grade != "miss":
		gauge.surge()
		text += (
			"  "
			+ Kit.tr_f(
				"ui.breath_gain",
				[Kit.num(snappedf(float(event.payload["qi"]), 0.1)), st().breath_combo]
			)
		)
	if grade == "perfect":
		Feel.perfect()
		Feel.cue("claim")
	else:
		Feel.cue("tap" if grade == "good" else "deny")
	_say(text, {"perfect": "gold", "good": "jade"}.get(grade, "text-muted"))


func _say(text: String, tone: String) -> void:
	_grade.text = text
	_grade.add_theme_color_override("font_color", Tokens.c(tone))
	Feel.punch(_grade, 1.3)
	_grade.modulate.a = 1.0
	if _grade.has_meta("fade"):
		(_grade.get_meta("fade") as Tween).kill()
	var tw: Tween = Ui.tween(_grade)
	tw.tween_interval(1.0)
	tw.tween_property(_grade, "modulate:a", 0.0, 0.4)
	_grade.set_meta("fade", tw)


func _heal() -> void:
	var pill: String = LifeInfo.heal_item(st(), db())
	if pill != "":
		Nav.sheet("item", pill)
	else:
		Nav.sheet("pills")


func _on_chest() -> void:
	if Nav.welcome.is_empty():
		Nav.sheet("gifts")
		return
	var report: Dictionary = Nav.welcome
	Nav.welcome = {}
	GameSession.welcome = {}
	Game.dismiss_offline()
	Nav.celebrate(Moments.welcome(report))
	tick()
