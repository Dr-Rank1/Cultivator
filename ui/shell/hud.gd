class_name Hud
extends VBoxContainer

## Top bar, Next Goal chip, and the lesson strip.

var bag: FeelButton
var goal: Dictionary = {}
var _seal: SealStamp
var _name: Label
var _realm: Label
var _life: Control
var _money: Dictionary = {}
var _goal_text: Label
var _goal_icon: TextureRect
var _goal: FeelButton
var _lesson: PanelContainer
var _lesson_text: Label
var _lesson_skip: FeelButton
var _hint: String = ""
var _known: int = -1


func _init() -> void:
	add_theme_constant_override("separation", 8)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_seal = Look.my_seal(120)
	var avatar: FeelButton = Ui.tap(_seal, tr("ui.profile"), Nav.sheet.bind("profile", ""))
	_name = Kit.label("", "LabelBody")
	_name.autowrap_mode = TextServer.AUTOWRAP_OFF
	_name.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_realm = Kit.label("", "LabelChipGold")
	_life = Control.new()
	_life.custom_minimum_size = Vector2(200, 24)
	_life.draw.connect(_draw_life)
	var who: VBoxContainer = Kit.col([_name, _realm, _life], 0)
	who.alignment = BoxContainer.ALIGNMENT_CENTER
	var purse: VBoxContainer = Kit.col([], 0)
	purse.size_flags_horizontal = Control.SIZE_SHRINK_END
	for id: String in ["stones", "insight"]:
		purse.add_child(_purse(id))
	bag = FeelButton.round_icon("bag", tr("ui.bag"), Nav.go.bind("bag", ""), 104, false)
	bag.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	if Settings.large_text:
		var lower: HBoxContainer = Kit.row([], 16, true)
		for child: Node in purse.get_children():
			purse.remove_child(child)
			lower.add_child(child)
		purse.free()
		add_child(Kit.pad(Kit.col([Kit.row([avatar, who, bag]), lower], 0), 24, 16))
	else:
		add_child(Kit.pad(Kit.row([avatar, who, purse, bag], 16), 24, 8))
	_goal_icon = Kit.glyph("goal", 40, Tokens.c("gold"))
	_goal_text = Kit.label("", "LabelChip")
	var strip: PanelContainer = Kit.panel(
		"ChipGold",
		Kit.pad(Kit.row([_goal_icon, _goal_text, Kit.glyph("next", 28, Tokens.c("gold"))]), 8, 8, 8)
	)
	_goal = Ui.tap(strip, "", func() -> void: Nav.follow(goal))
	add_child(Kit.pad(_goal, 32))
	_lesson_text = Kit.label("", "LabelChipInfo")
	_lesson_skip = Kit.button(tr("ui.skip"), _skip, "ChipButton")
	_lesson = Kit.panel(
		"ToastCard",
		Kit.row([Kit.glyph("info", 40, Tokens.c("azure-text")), _lesson_text, _lesson_skip])
	)
	_lesson.visible = false
	add_child(Kit.pad(_lesson, 32))


func _purse(id: String) -> FeelButton:
	var look: Array = Look.of("currency", id, [])
	var chip: CurrencyChip = CurrencyChip.new(look[0], "", Tokens.c(look[1]))
	chip.text_node.custom_minimum_size.x = 72
	var plus: Label = Kit.line("+", "LabelChipGold")
	plus.custom_minimum_size.x = 24
	chip.get_child(0).add_child(plus)
	_money[id] = chip
	var wrap: CenterContainer = Ui.center(chip)
	return Ui.tap(wrap, Look.item_name(id), Nav.sheet.bind("earn", id))


func refresh() -> void:
	var state: GameState = Game.sim.state
	var worn: Dictionary = Honors.worn(state, Game.content)
	_seal.carve(str(worn.get("seal", "seal_peak")), str(worn.get("tone", "red")))
	Ui.set_text(_name, state.cultivator_name)
	Ui.set_text(
		_realm,
		"%s · %s" % [Look.realm_name(state.realm_id), Look.stage(state.realm_id, state.stage_index)]
	)
	_life.queue_redraw()
	(_money["stones"] as CurrencyChip).show_value(floorf(state.stones))
	(_money["insight"] as CurrencyChip).show_value(floorf(state.insight))
	var owned: int = state.owned_artifacts.size()
	if _known >= 0 and owned > _known:
		bag.set_new(true)
	if is_instance_valid(Nav.shell) and str(Nav.shell.get("page_id")) == "bag":
		bag.set_new(false)
	_known = owned
	goal = NextGoal.pick(state, Game.content)
	var text: String = goal_text(goal)
	if text != _goal_text.text:
		_goal_text.text = text
		_goal.accessibility_name = text
		_goal_icon.texture = Kit.icon(str(Look.of("goals", str(goal["kind"]), "goal")))
		if is_inside_tree():
			Feel.punch(_goal_icon, 1.5)
	_refresh_lesson(state)


static func goal_text(pick: Dictionary) -> String:
	var line: String = Ui.t(str(pick.get("key", "")))
	return line % Ui.t(str(pick.get("name_key", ""))) if line.contains("%s") else line


func _draw_life() -> void:
	var state: GameState = Game.sim.state
	var left: float = LifeInfo.life_left(state)
	var low: bool = LifeInfo.low_life(state, Game.content)
	var y: float = _life.size.y * 0.5
	var w: float = minf(_life.size.x, 320.0) - 12.0
	_life.draw_line(Vector2(0, y), Vector2(w, y), Tokens.c("ink-slate"), 6.0)
	var tip: Vector2 = Vector2(w * left, y)
	_life.draw_line(Vector2(0, y), tip, Tokens.c("cinnabar" if low else "gold-deep"), 8.0)
	_life.draw_circle(tip, 12.0, Tokens.c("cinnabar", 0.4))
	_life.draw_circle(tip, 7.0, Tokens.c("cinnabar-text" if low else "gold"))


func _refresh_lesson(state: GameState) -> void:
	if state.qi > 0.0 and state.tutorial_step == 0 and not state.tutorial_done:
		Game.send(SimCommand.new("tutorial_advance", {"step_id": "meditate"}))
	var key: String = TutorialFlow.current_key(state, Game.content)
	if key == "":
		if _hint == "":
			var due: String = TutorialFlow.due_hint(state, Game.content)
			if due != "":
				var got: SimResult = Game.send(SimCommand.new("hint_take", {"hint_id": due}))
				_hint = str(got.data.get("text_key", ""))
		key = _hint
	if key != "" and not _lesson.visible:
		Feel.pop_in(_lesson)
	_lesson.visible = key != ""
	if key != "":
		Ui.set_text(_lesson_text, tr(key))
		_lesson_skip.say(tr("ui.hint_ok" if _hint != "" else "ui.skip"))


func _skip() -> void:
	if _hint != "":
		_hint = ""
	else:
		Game.send(SimCommand.new("tutorial_skip"))
	_lesson.visible = false
