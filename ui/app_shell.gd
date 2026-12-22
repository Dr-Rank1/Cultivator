extends Control

## Portrait shell: new life, cultivate, sealed tabs, death, and offline summary.

var _new_life: VBoxContainer
var _cultivate: ScrollContainer
var _sealed: VBoxContainer
var _tabs: HBoxContainer
var _death: PanelContainer
var _offline: PanelContainer
var _offline_body: Label
var _margin: MarginContainer
var _tab: String = "cultivate"
var _training: ScrollContainer
var _combat: Control
var _settings: PanelContainer
var _column: VBoxContainer
var _prep: PanelContainer
var _tribulation: Control


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = InkTheme.make_theme()
	var background: ColorRect = ColorRect.new()
	background.color = InkTheme.PAPER
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(background)
	_margin = MarginContainer.new()
	_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_margin)
	_apply_safe_area()
	_column = VBoxContainer.new()
	_column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_column.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_column.add_theme_constant_override("separation", 12)
	_margin.add_child(_column)
	var column: VBoxContainer = _column
	_new_life = VBoxContainer.new()
	_new_life.set_script(load("res://ui/new_life_screen.gd"))
	_new_life.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(_new_life)
	_cultivate = ScrollContainer.new()
	_cultivate.set_script(load("res://ui/cultivate_screen.gd"))
	column.add_child(_cultivate)
	_sealed = VBoxContainer.new()
	_sealed.set_script(load("res://ui/sealed_screen.gd"))
	column.add_child(_sealed)
	_tabs = HBoxContainer.new()
	_tabs.add_theme_constant_override("separation", 8)
	column.add_child(_tabs)
	for tab_id: String in ["cultivate", "adventure", "cave", "sect", "dao"]:
		var button: Button = InkTheme.button(tr("ui.%s" % tab_id))
		button.pressed.connect(_on_tab.bind(tab_id))
		_tabs.add_child(button)
	_death = _make_overlay(
		tr("ui.death_title"), tr("ui.death_body"), tr("ui.karmic_return"), _on_return
	)
	_offline = _make_overlay(tr("ui.offline_title"), "", tr("ui.offline_ok"), _on_offline_ok)
	_offline_body = _offline.get_node("Pad/Box/Body") as Label
	_training = ScrollContainer.new()
	_training.set_script(load("res://ui/training_screen.gd"))
	_training.visible = false
	column.add_child(_training)
	_combat = Control.new()
	_combat.set_script(load("res://ui/combat_screen.gd"))
	_combat.visible = false
	add_child(_combat)
	_settings = PanelContainer.new()
	_settings.set_script(load("res://ui/settings_panel.gd"))
	add_child(_settings)
	_new_life.connect("began", _refresh_visibility)
	_cultivate.connect("training_requested", _open_training)
	_cultivate.connect("settings_requested", _open_settings)
	_cultivate.connect("tribulation_requested", _open_prep)
	_prep = PanelContainer.new()
	_prep.set_script(load("res://ui/tribulation_prep_screen.gd"))
	add_child(_prep)
	_tribulation = Control.new()
	_tribulation.set_script(load("res://ui/tribulation_screen.gd"))
	_tribulation.visible = false
	add_child(_tribulation)
	_prep.connect("closed", _close_prep)
	_prep.connect("begun", _start_tribulation)
	_tribulation.connect("closed", _close_tribulation)
	_tribulation.connect("retry_prep", _open_prep)
	_training.connect("fight_requested", _start_fight)
	_training.connect("closed", _close_training)
	_combat.connect("closed", _close_combat)
	EventBus.save_message.connect(_on_save_message)
	_refresh_visibility()
	if Game.show_offline:
		_show_offline()


func _process(_delta: float) -> void:
	if _cultivate.visible and _cultivate.has_method("refresh"):
		_cultivate.call("refresh")
	if Game.tribulation != null and not _tribulation.visible:
		_start_tribulation()
	if Game.sim != null and Game.sim.state.dead and not _combat.visible:
		_death.visible = true


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST and _tribulation != null and _tribulation.visible:
		return
	if what == NOTIFICATION_WM_GO_BACK_REQUEST and _combat.visible:
		if Game.combat != null and Game.combat.state.outcome == "ongoing":
			_combat.call("_on_pause")
		else:
			_combat.call("_on_close")


func _on_tab(tab_id: String) -> void:
	_tab = tab_id
	_refresh_visibility()


func _refresh_visibility() -> void:
	var started: bool = Game.sim != null and Game.sim.state.life_started
	var fighting: bool = _combat != null and _combat.visible
	var training: bool = _training != null and _training.visible
	var trial: bool = _tribulation != null and _tribulation.visible
	_new_life.visible = not started
	_tabs.visible = started and not fighting and not training and not trial
	_cultivate.visible = (
		started and _tab == "cultivate" and not fighting and not training and not trial
	)
	_sealed.visible = (
		started and _tab != "cultivate" and not fighting and not training and not trial
	)
	if _training != null:
		_training.visible = started and training and not fighting and not trial
	if _combat != null:
		_combat.visible = fighting
	_margin.visible = not fighting and not trial
	if _sealed.visible and _sealed.has_method("show_tab"):
		_sealed.call("show_tab", "ui.%s" % _tab)
	if _new_life.has_method("refresh"):
		_new_life.call("refresh")
	_death.visible = Game.sim != null and Game.sim.state.dead and not fighting


func _open_prep() -> void:
	if _prep.has_method("open"):
		_prep.call("open")


func _close_prep() -> void:
	if _prep.has_method("refresh"):
		_prep.visible = false


func _start_tribulation() -> void:
	_prep.visible = false
	_tribulation.visible = true
	if _tribulation.has_method("begin_trial"):
		_tribulation.call("begin_trial")
	_refresh_visibility()


func _close_tribulation() -> void:
	_tribulation.visible = false
	_refresh_visibility()


func _open_training() -> void:
	_training.visible = true
	_refresh_visibility()


func _close_training() -> void:
	_training.visible = false
	_refresh_visibility()


func _open_settings() -> void:
	if _settings.has_method("open"):
		_settings.call("open")


func _start_fight(enemy_id: String) -> void:
	Game.start_duel(enemy_id)
	_training.visible = false
	_combat.visible = true
	if _combat.has_method("begin_fight"):
		_combat.call("begin_fight")
	_refresh_visibility()


func _close_combat() -> void:
	_combat.visible = false
	_refresh_visibility()


func _on_return() -> void:
	Game.send(SimCommand.new("karmic_return"))
	_tab = "cultivate"
	_refresh_visibility()


func _on_offline_ok() -> void:
	Game.dismiss_offline()
	_offline.visible = false


func _show_offline() -> void:
	_offline_body.text = (
		"%s %s\n%s %s\n%s %s"
		% [
			tr("ui.offline_away"),
			"%s %s" % [NumberFormat.format(Game.offline_seconds), tr("ui.seconds")],
			tr("ui.offline_qi"),
			NumberFormat.format(Game.offline_qi),
			tr("ui.offline_age"),
			NumberFormat.format(Game.offline_years),
		]
	)
	_offline.visible = true


func _on_save_message(message_key: String) -> void:
	if message_key == "error.save_recovered":
		_offline_body.text = tr(message_key)
		_offline.visible = true


func _make_overlay(
	title: String, body: String, action: String, handler: Callable
) -> PanelContainer:
	var panel: PanelContainer = PanelContainer.new()
	panel.visible = false
	panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(panel)
	var pad: MarginContainer = MarginContainer.new()
	pad.name = "Pad"
	pad.add_theme_constant_override("margin_left", 48)
	pad.add_theme_constant_override("margin_right", 48)
	pad.add_theme_constant_override("margin_top", 240)
	pad.add_theme_constant_override("margin_bottom", 240)
	panel.add_child(pad)
	var box: VBoxContainer = VBoxContainer.new()
	box.name = "Box"
	box.add_theme_constant_override("separation", 20)
	pad.add_child(box)
	box.add_child(InkTheme.label(title, 48, InkTheme.INK, true))
	var body_label: Label = InkTheme.label(body, 32, InkTheme.INK)
	body_label.name = "Body"
	box.add_child(body_label)
	var button: Button = InkTheme.button(action)
	button.pressed.connect(handler)
	box.add_child(button)
	return panel


func _apply_safe_area() -> void:
	var window_size: Vector2i = DisplayServer.window_get_size()
	var safe: Rect2i = DisplayServer.get_display_safe_area()
	var view: Vector2 = get_viewport().get_visible_rect().size
	var scale_x: float = view.x / maxf(float(window_size.x), 1.0)
	var scale_y: float = view.y / maxf(float(window_size.y), 1.0)
	var left: int = maxi(int(float(safe.position.x) * scale_x), 24)
	var top: int = maxi(int(float(safe.position.y) * scale_y), 36)
	var right: int = maxi(int(float(window_size.x - safe.end.x) * scale_x), 24)
	var bottom: int = maxi(int(float(window_size.y - safe.end.y) * scale_y), 24)
	_margin.add_theme_constant_override("margin_left", left)
	_margin.add_theme_constant_override("margin_top", top)
	_margin.add_theme_constant_override("margin_right", right)
	_margin.add_theme_constant_override("margin_bottom", bottom)
