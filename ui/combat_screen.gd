extends Control

## Portrait duel screen. Reads CombatState and sends commands.

signal closed

var _enemy_name: Label
var _enemy_meta: Label
var _enemy_hp: ProgressBar
var _telegraph: ProgressBar
var _intent: Label
var _field: Control
var _player_hp: Label
var _player_qi: Label
var _resonance: Label
var _techs: GridContainer
var _guard: Button
var _auto: Button
var _flee: Button
var _panels: RefCounted
var _fx: Control
var _debug: Control
var _prev_player_hp: float = -1.0
var _prev_enemy_hp: float = -1.0
var _prev_stagger: bool = false
var _swipe_from: Vector2 = Vector2.ZERO
var _guard_msec: int = 0
var _tech_buttons: Array[Button] = []
var _tech_sweeps: Array[ProgressBar] = []
var _tech_ids: Array[String] = []
var _heal: Button


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var night: ColorRect = ColorRect.new()
	night.color = InkTheme.NIGHT
	night.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	night.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(night)
	var margin: MarginContainer = MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 24)
	margin.add_theme_constant_override("margin_right", 24)
	margin.add_theme_constant_override("margin_top", 28)
	margin.add_theme_constant_override("margin_bottom", 20)
	add_child(margin)
	var column: VBoxContainer = VBoxContainer.new()
	column.add_theme_constant_override("separation", 10)
	margin.add_child(column)
	_enemy_name = InkTheme.label("", Settings.font_size(44), InkTheme.PAPER, true)
	_enemy_name.mouse_filter = Control.MOUSE_FILTER_STOP
	_enemy_name.gui_input.connect(_on_debug_tap)
	column.add_child(_enemy_name)
	_enemy_meta = InkTheme.label("", Settings.font_size(32), InkTheme.MIST)
	column.add_child(_enemy_meta)
	_enemy_hp = InkTheme.bar(InkTheme.CINNABAR)
	column.add_child(_enemy_hp)
	_intent = InkTheme.label("", Settings.font_size(32), InkTheme.GOLD)
	column.add_child(_intent)
	_telegraph = InkTheme.bar(InkTheme.GOLD)
	column.add_child(_telegraph)
	column.add_child(InkTheme.label(tr("ui.combat_hint"), Settings.font_size(28), InkTheme.MIST))
	_field = Control.new()
	_field.custom_minimum_size = Vector2(0, 280)
	_field.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_field.gui_input.connect(_on_field_input)
	column.add_child(_field)
	_fx = Control.new()
	_fx.set_script(load("res://ui/combat_fx.gd"))
	_field.add_child(_fx)
	_fx.call("setup", self)
	_player_hp = InkTheme.label("", Settings.font_size(32), InkTheme.PAPER)
	column.add_child(_player_hp)
	_player_qi = InkTheme.label("", Settings.font_size(32), InkTheme.MIST)
	column.add_child(_player_qi)
	_resonance = InkTheme.label("", Settings.font_size(32), InkTheme.GOLD)
	column.add_child(_resonance)
	_techs = GridContainer.new()
	_techs.columns = 2
	_techs.add_theme_constant_override("h_separation", 10)
	_techs.add_theme_constant_override("v_separation", 10)
	column.add_child(_techs)
	for _i: int in 4:
		var button: Button = InkTheme.night_button("")
		button.pressed.connect(_on_cast_slot.bind(_tech_buttons.size()))
		_techs.add_child(button)
		_tech_buttons.append(button)
		_tech_sweeps.append(InkTheme.cooldown_sweep(button))
		_tech_ids.append("")
	_heal = InkTheme.night_button(tr("item.heal_pill"))
	_heal.pressed.connect(_on_heal)
	column.add_child(_heal)
	_guard = InkTheme.night_button(tr("ui.guard"))
	_guard.button_down.connect(_on_guard_down)
	_guard.button_up.connect(_on_guard_up)
	column.add_child(_guard)
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	column.add_child(row)
	_auto = InkTheme.night_button(tr("ui.auto"))
	_auto.pressed.connect(_on_auto)
	row.add_child(_auto)
	var pause_btn: Button = InkTheme.night_button(tr("ui.pause"))
	pause_btn.pressed.connect(_on_pause)
	row.add_child(pause_btn)
	_flee = InkTheme.night_button(tr("ui.flee"))
	_flee.pressed.connect(_on_flee)
	row.add_child(_flee)
	_panels = load("res://ui/combat_panels.gd").new()
	_panels.call("build", self, _on_resume, _on_close)
	_debug = PanelContainer.new()
	_debug.set_script(load("res://ui/combat_debug.gd"))
	add_child(_debug)


func _process(delta: float) -> void:
	if visible:
		refresh()
		if _fx.has_method("tick_shake"):
			_fx.call("tick_shake", delta)


func refresh() -> void:
	if Game.combat == null:
		return
	var state: CombatState = Game.combat.state
	var enemy: Dictionary = Game.content.enemies.get(state.enemy_id, {})
	_enemy_name.text = tr(str(enemy.get("name_key", state.enemy_id)))
	_enemy_meta.text = (
		"%s %s  %s %s"
		% [
			InkTheme.element_glyph(state.enemy.element),
			tr("element.%s" % state.enemy.element),
			tr("ui.phase"),
			NumberFormat.format(float(state.phase)),
		]
	)
	_enemy_hp.max_value = maxf(state.enemy.max_hp, 1.0)
	_enemy_hp.value = state.enemy.hp
	var intent: Dictionary = Game.combat.current_intent()
	var total: int = int(intent.get("telegraph_ticks", 12))
	_telegraph.max_value = float(maxi(total, 1))
	_telegraph.value = float(total - state.telegraph_left)
	var targeting: String = str(intent.get("targeting", "single"))
	_intent.text = (
		"%s  %s  %s"
		% [
			tr("intent.%s" % state.intent_id),
			(
				"%s %s"
				% [
					"■" if targeting == "area" else "▲",
					tr("ui.area" if targeting == "area" else "ui.single")
				]
			),
			NumberFormat.format(float(state.telegraph_left)),
		]
	)
	CombatQuick.refresh(_heal)
	_player_hp.text = (
		"%s %s / %s"
		% [
			tr("ui.hp"),
			NumberFormat.format(state.player.hp),
			NumberFormat.format(state.player.max_hp)
		]
	)
	_player_qi.text = (
		"%s %s / %s"
		% [
			tr("ui.qi"),
			NumberFormat.format(state.player.qi),
			NumberFormat.format(state.player.max_qi)
		]
	)
	_resonance.text = "%s %s" % [tr("ui.resonance"), InkTheme.pips(state.player.resonance)]
	_refresh_techs(state)
	_flee.visible = state.can_flee
	_flee.disabled = not state.can_flee
	_auto.text = tr("ui.auto_on" if Game.combat_auto else "ui.auto")
	if _fx.has_method("note_hits"):
		_fx.call("note_hits", state, _prev_player_hp, _prev_enemy_hp, _prev_stagger)
	_prev_player_hp = state.player.hp
	_prev_enemy_hp = state.enemy.hp
	_prev_stagger = state.enemy.staggered
	if _debug.has_method("refresh"):
		_debug.call("refresh")
	if state.outcome != "ongoing":
		_panels.call("show_result", state)


func _refresh_techs(state: CombatState) -> void:
	var shown: Array[String] = _shown_loadout()
	var i: int = 0
	for technique_id: String in shown:
		_tech_ids[i] = technique_id
		var tech: Dictionary = Game.content.techniques.get(technique_id, {})
		var cd: int = int(state.player.cooldowns.get(technique_id, 0))
		_tech_buttons[i].text = (
			"%s %s\n%s %s  %s %s"
			% [
				InkTheme.element_glyph(str(tech.get("element", ""))),
				tr(str(tech.get("name_key", technique_id))),
				tr("ui.qi"),
				NumberFormat.format(float(tech.get("qi_cost", 0.0))),
				tr("ui.cd"),
				NumberFormat.format(float(cd)),
			]
		)
		_tech_buttons[i].disabled = cd > 0 or state.player.qi < float(tech.get("qi_cost", 0.0))
		var total: float = maxf(float(tech.get("cooldown_ticks", 1)), 1.0)
		_tech_sweeps[i].visible = cd > 0
		_tech_sweeps[i].value = 0.0 if cd <= 0 else float(cd) / total
		i += 1


func _shown_loadout() -> Array[String]:
	var all: Array[String] = Game.combat_loadout()
	if all.size() <= 4:
		return all
	return [all[0], all[1], all[2], all[all.size() - 1]]


func _on_cast_slot(index: int) -> void:
	if index < 0 or index >= _tech_ids.size() or _tech_ids[index] == "":
		return
	Game.send_combat("cast", {"technique_id": _tech_ids[index]})


func _on_guard_down() -> void:
	_guard_msec = Time.get_ticks_msec()
	Game.send_combat("guard_on")
	Game.send(SimCommand.new("mandate_note", {"kind": "guard"}))
	Game.send(SimCommand.new("tutorial_advance", {"step_id": "guard"}))


func _on_guard_up() -> void:
	Game.send_combat("guard_off")
	if Time.get_ticks_msec() - _guard_msec <= 220:
		Game.send_combat("parry")


func _on_field_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var touch: InputEventScreenTouch = event
		if touch.pressed:
			_swipe_from = touch.position
		elif _swipe_from.distance_to(touch.position) >= 80.0:
			Game.send_combat("dodge")
	elif event is InputEventMouseButton:
		var mouse: InputEventMouseButton = event
		if mouse.pressed:
			_swipe_from = mouse.position
		elif _swipe_from.distance_to(mouse.position) >= 80.0:
			Game.send_combat("dodge")


func _on_auto() -> void:
	Game.combat_auto = not Game.combat_auto


func _on_pause() -> void:
	Game.combat_paused = true
	(_panels.get("pause") as PanelContainer).visible = true


func _on_resume() -> void:
	Game.combat_paused = false
	(_panels.get("pause") as PanelContainer).visible = false


func _on_heal() -> void:
	CombatQuick.use_heal()
	refresh()


func _on_flee() -> void:
	Game.send_combat("flee")


func _on_close() -> void:
	_panels.call("hide_all")
	Game.end_duel()
	closed.emit()


func _on_debug_tap(event: InputEvent) -> void:
	var pressed: bool = false
	if DisplayServer.is_touchscreen_available():
		pressed = event is InputEventScreenTouch and (event as InputEventScreenTouch).pressed
	elif event is InputEventMouseButton:
		pressed = (event as InputEventMouseButton).pressed
	if pressed and _debug.has_method("note_tap"):
		_debug.call("note_tap")


func begin_fight() -> void:
	_prev_player_hp = -1.0
	_prev_enemy_hp = -1.0
	_panels.call("hide_all")
	refresh()
