extends Control

## Full-screen tribulation. Reads TribulationState and sends commands.

signal closed
signal retry_prep

var _dao: Label
var _meta: Label
var _shield: ProgressBar
var _hint: Label
var _lanes: Array[Button] = []
var _heart_box: VBoxContainer
var _heart_prompt: Label
var _choice_a: Button
var _choice_b: Button
var _absorb_box: VBoxContainer
var _beat: ProgressBar
var _hold: Button
var _release: Button
var _result: VBoxContainer
var _result_title: Label
var _result_body: Label
var _fx: Control
var _prev_wave: int = -1
var _prev_act: int = 0
var _holding: bool = false
var _last_lanes: Array[int] = []


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var night: ColorRect = ColorRect.new()
	night.color = InkTheme.NIGHT
	night.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	night.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(night)
	ShellChrome.add_night_art(self, "tribulation")
	_fx = Control.new()
	_fx.set_script(load("res://ui/tribulation_fx.gd"))
	add_child(_fx)
	var margin: MarginContainer = MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(margin)
	ShellChrome.apply_safe_area(self, margin)
	var column: VBoxContainer = VBoxContainer.new()
	column.add_theme_constant_override("separation", 10)
	margin.add_child(column)
	_dao = InkTheme.label("", 36, InkTheme.INK, true)
	column.add_child(_dao)
	_meta = InkTheme.label("", 32, InkTheme.INK)
	column.add_child(_meta)
	_shield = InkTheme.bar(InkTheme.GOLD)
	column.add_child(_shield)
	_hint = InkTheme.label(tr("ui.tribulation_hint"), 32, InkTheme.INK)
	column.add_child(_hint)
	var lane_row: HBoxContainer = HBoxContainer.new()
	lane_row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	lane_row.add_theme_constant_override("separation", 10)
	column.add_child(lane_row)
	for i: int in 3:
		var lane_label: String = "%s %s" % [tr("ui.lane"), NumberFormat.format(float(i + 1))]
		var lane: Button = InkTheme.night_button(lane_label)
		lane.size_flags_vertical = Control.SIZE_EXPAND_FILL
		lane.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lane.pressed.connect(_on_lane.bind(i))
		lane_row.add_child(lane)
		_lanes.append(lane)
	_heart_box = VBoxContainer.new()
	_heart_box.add_theme_constant_override("separation", 10)
	column.add_child(_heart_box)
	_heart_prompt = InkTheme.label("", 32, InkTheme.INK)
	_heart_box.add_child(_heart_prompt)
	_choice_a = InkTheme.night_button("")
	_choice_a.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_choice_a.pressed.connect(_on_choice.bind(0))
	_heart_box.add_child(_choice_a)
	_choice_b = InkTheme.night_button("")
	_choice_b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_choice_b.pressed.connect(_on_choice.bind(1))
	_heart_box.add_child(_choice_b)
	_absorb_box = VBoxContainer.new()
	_absorb_box.add_theme_constant_override("separation", 10)
	column.add_child(_absorb_box)
	_beat = InkTheme.bar(InkTheme.CINNABAR)
	_absorb_box.add_child(_beat)
	_hold = InkTheme.night_button(tr("ui.hold_absorb"))
	_hold.button_down.connect(_on_hold)
	_absorb_box.add_child(_hold)
	_release = InkTheme.night_button(tr("ui.release_absorb"))
	_release.pressed.connect(_on_release)
	_absorb_box.add_child(_release)
	_result = VBoxContainer.new()
	_result.add_theme_constant_override("separation", 12)
	column.add_child(_result)
	_result_title = InkTheme.label("", 48, InkTheme.INK, true)
	_result.add_child(_result_title)
	_result_body = InkTheme.label("", 32, InkTheme.INK)
	_result.add_child(_result_body)
	var back: Button = InkTheme.night_button(tr("ui.return_prep"))
	back.pressed.connect(_on_return)
	_result.add_child(back)
	for label: Label in [_dao, _meta, _hint, _heart_prompt, _result_title, _result_body]:
		InkTheme.back_with_paper(label)


func begin_trial() -> void:
	_prev_wave = -1
	_prev_act = 0
	_holding = false
	refresh()


func _process(_delta: float) -> void:
	if visible:
		refresh()


func refresh() -> void:
	if Game.tribulation == null:
		return
	var state: TribulationState = Game.tribulation.state
	_dao.text = _dao_line(state)
	_meta.text = _meta_line(state)
	_shield.value = state.shield
	_refresh_acts(state)
	_refresh_lanes(state)
	_refresh_heart(state)
	_refresh_absorb(state)
	_refresh_result(state)
	_note_strikes(state)


func _refresh_acts(state: TribulationState) -> void:
	var thunder: bool = state.act == 1 and state.outcome == "ongoing"
	var heart: bool = state.act == 2 and state.outcome == "ongoing"
	var absorb: bool = state.act == 3 and state.outcome == "ongoing"
	for lane: Button in _lanes:
		lane.visible = thunder
	_hint.visible = thunder
	if thunder:
		_hint.text = tr("ui.tribulation_hint")
	_heart_box.visible = heart
	_absorb_box.visible = absorb
	_result.visible = state.outcome != "ongoing"
	if (not thunder or state.outcome != "ongoing") and _fx.has_method("clear_bolts"):
		_fx.call("clear_bolts")


func _refresh_lanes(state: TribulationState) -> void:
	for i: int in 3:
		var lane: Button = _lanes[i]
		var struck: bool = state.struck_lanes.has(i)
		var guarded: bool = state.guard_left[i] > 0
		if struck:
			lane.modulate = InkTheme.GOLD if not guarded else InkTheme.JADE
		else:
			lane.modulate = InkTheme.MIST
		var mark: String = ("◆ " if guarded else "▲ ") if struck else ""
		lane.text = "%s%s %d" % [mark, tr("ui.lane"), i + 1]
		lane.disabled = state.telegraph_left <= 0


func _refresh_heart(state: TribulationState) -> void:
	if state.act != 2:
		return
	var node: Dictionary = Game.tribulation.current_heart()
	_heart_prompt.text = tr(str(node.get("prompt_key", "heart.doubt")))
	var choices: Variant = node.get("choices", [])
	if typeof(choices) != TYPE_ARRAY or (choices as Array).size() < 2:
		return
	var rows: Array = choices
	_choice_a.text = tr(str((rows[0] as Dictionary).get("label_key", "")))
	_choice_b.text = tr(str((rows[1] as Dictionary).get("label_key", "")))


func _refresh_absorb(state: TribulationState) -> void:
	if state.act != 3 or state.outcome != "ongoing":
		return
	var beat: float = float(Game.tribulation.absorb_beat())
	_beat.value = clampf(float(state.absorb_tick) / maxf(beat, 1.0), 0.0, 1.0)
	_hint.visible = true
	_hint.text = "%s  %s %s" % [tr("ui.absorb_hint"), tr("ui.beat"), NumberFormat.format(beat)]


func _refresh_result(state: TribulationState) -> void:
	if state.outcome == "ongoing":
		return
	_result_title.text = tr("ui.%s" % _outcome_key(state.outcome))
	_result_body.text = (
		"%s %s\n%s"
		% [
			tr("ui.score"),
			NumberFormat.format(state.score),
			tr("dao.%s" % _dao_outcome(state.outcome)),
		]
	)


func _note_strikes(state: TribulationState) -> void:
	if state.act != _prev_act:
		_prev_act = state.act
		if state.act == 2:
			Haptics.crescendo()
		if state.act == 3:
			Haptics.crescendo()
	if state.wave_index != _prev_wave and state.wave_index > 0:
		if _fx.has_method("strike"):
			_fx.call("strike", _last_lanes, state.near_miss)
		Haptics.thunder()
		Audio.play_ui("thunder")
	_prev_wave = state.wave_index
	_last_lanes = state.struck_lanes.duplicate()


func _meta_line(state: TribulationState) -> String:
	var act_key: String = "ui.act_thunder"
	if state.act == 2:
		act_key = "ui.act_heart"
	elif state.act == 3:
		act_key = "ui.act_absorb"
	if state.act == 1:
		return (
			"%s %s / %s    %s %s"
			% [
				tr("ui.wave"),
				NumberFormat.format(float(mini(state.wave_index + 1, state.waves_total))),
				NumberFormat.format(float(state.waves_total)),
				tr("ui.shield"),
				NumberFormat.format(state.shield * 100.0),
			]
		)
	return "%s    %s %s" % [tr(act_key), tr("ui.shield"), NumberFormat.format(state.shield * 100.0)]


func _dao_line(state: TribulationState) -> String:
	if state.acts <= 1:
		return tr("dao.awakening")
	if state.act == 2:
		return tr("dao.heart")
	if state.act == 3:
		return tr("dao.absorb")
	return tr("dao.thunder")


func _outcome_key(outcome: String) -> String:
	if outcome == "failed":
		return "tribulation_failed"
	return outcome


func _dao_outcome(outcome: String) -> String:
	if outcome == "ascend":
		return "ascend"
	if outcome == "wounded":
		return "wound"
	return "fail"


func _on_lane(lane: int) -> void:
	Game.send_tribulation("guard_lane", {"lane": lane})
	refresh()


func _on_choice(index: int) -> void:
	if Game.tribulation == null:
		return
	var node: Dictionary = Game.tribulation.current_heart()
	var choices: Variant = node.get("choices", [])
	if typeof(choices) != TYPE_ARRAY or index >= (choices as Array).size():
		return
	var choice: Dictionary = (choices as Array)[index]
	Game.send_tribulation("heart_choice", {"choice_id": str(choice.get("id", ""))})
	refresh()


func _on_hold() -> void:
	_holding = true
	Game.send_tribulation("absorb_hold")


func _on_release() -> void:
	if not _holding:
		Game.send_tribulation("absorb_hold")
	Game.send_tribulation("absorb_release")
	_holding = false
	refresh()


func _on_return() -> void:
	Game.finish_tribulation()
	closed.emit()
	if Game.last_tribulation_outcome != "ascend":
		retry_prep.emit()
