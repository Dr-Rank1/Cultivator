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
var _adventure: ScrollContainer
var _balloon: PanelContainer
var _toast: PanelContainer
var _event_id: String = ""
var _bag: PanelContainer
var _alchemy: PanelContainer
var _artifacts: PanelContainer
var _cave: ScrollContainer
var _sect: ScrollContainer
var _realm: PanelContainer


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
	ShellChrome.apply_safe_area(self, _margin)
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
	_adventure = ScrollContainer.new()
	_adventure.set_script(load("res://ui/adventure_screen.gd"))
	column.add_child(_adventure)
	var home: Dictionary = ShellChrome.attach_home_screens(column)
	_cave = home["cave"]
	_sect = home["sect"]
	_tabs = ShellChrome.add_tabs(column, _on_tab)
	_death = ShellChrome.overlay(
		self, tr("ui.death_title"), tr("ui.death_body"), tr("ui.karmic_return"), _on_return
	)
	_offline = ShellChrome.overlay(
		self, tr("ui.offline_title"), "", tr("ui.offline_ok"), _on_offline_ok
	)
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
	_cultivate.connect("training_requested", _set_training.bind(true))
	_cultivate.connect("settings_requested", _open_settings)
	_cultivate.connect("tribulation_requested", _open_prep)
	_cultivate.connect("bag_requested", _open_item.bind("bag"))
	_cultivate.connect("alchemy_requested", _open_item.bind("alchemy"))
	_cultivate.connect("artifacts_requested", _open_item.bind("artifacts"))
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
	_training.connect("closed", _set_training.bind(false))
	_combat.connect("closed", _close_combat)
	_balloon = PanelContainer.new()
	_balloon.set_script(load("res://ui/dialogue_balloon.gd"))
	add_child(_balloon)
	_toast = PanelContainer.new()
	_toast.set_script(load("res://ui/result_toast.gd"))
	add_child(_toast)
	var items: Dictionary = ShellChrome.attach_item_screens(self)
	_bag = items["bag"]
	_alchemy = items["alchemy"]
	_artifacts = items["artifacts"]
	_bag.connect("alchemy_requested", _open_item.bind("alchemy"))
	_bag.connect("artifacts_requested", _open_item.bind("artifacts"))
	_alchemy.connect("closed", _bag.refresh)
	_artifacts.connect("closed", _bag.refresh)
	_adventure.connect("fight_requested", _start_fight)
	_adventure.connect("realm_requested", _open_realm)
	_sect.connect("fight_requested", _start_fight)
	_realm = PanelContainer.new()
	_realm.set_script(load("res://ui/realm_screen.gd"))
	add_child(_realm)
	_realm.connect("fight_requested", _start_fight)
	_realm.connect("closed", _refresh_visibility)
	if Game.sim != null and RealmFlow.in_fight(Game.sim.state):
		_open_realm()
	_adventure.connect("event_requested", _open_event)
	_adventure.connect("toast_requested", _show_toast)
	_balloon.connect("finished", _on_event_finished)
	_balloon.connect("fight_requested", _start_fight)
	EventBus.save_message.connect(_on_save_message)
	_refresh_visibility()
	if Game.show_offline:
		_show_offline()


func _process(_delta: float) -> void:
	if _cultivate.visible and _cultivate.has_method("refresh"):
		_cultivate.call("refresh")
	ShellChrome.refresh_tab(_adventure)
	ShellChrome.refresh_tab(_cave)
	ShellChrome.refresh_tab(_sect)
	if _alchemy != null and _alchemy.visible and _alchemy.has_method("refresh"):
		_alchemy.call("refresh")
	if Game.tribulation != null and not _tribulation.visible:
		_start_tribulation()
	if Game.sim != null and Game.sim.state.dead and not _combat.visible:
		_death.visible = true
	if Game.show_offline and _offline != null and not _offline.visible:
		_show_offline()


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
	ShellChrome.show_tabs(
		_tabs, started and not fighting and not training and not trial and not _realm.visible
	)
	_cultivate.visible = (
		started and _tab == "cultivate" and not fighting and not training and not trial
	)
	var idle: bool = started and not fighting and not training and not trial
	ShellChrome.show_tab(_adventure, idle and _tab == "adventure")
	ShellChrome.show_tab(_cave, idle and _tab == "cave")
	ShellChrome.show_tab(_sect, idle and _tab == "sect")
	_sealed.visible = idle and _tab == "dao"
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


func _set_training(shown: bool) -> void:
	_training.visible = shown
	_refresh_visibility()


func _open_settings() -> void:
	_settings.call("open")


func _open_realm() -> void:
	_realm.call("open")
	_refresh_visibility()


func _open_item(which: String) -> void:
	ShellChrome.open_item(which, _bag, _alchemy, _artifacts)


func _start_fight(enemy_id: String) -> void:
	Game.start_duel(enemy_id)
	_training.visible = false
	_realm.visible = false
	_combat.visible = true
	if _combat.has_method("begin_fight"):
		_combat.call("begin_fight")
	_refresh_visibility()


func _close_combat() -> void:
	_combat.visible = false
	if _event_id != "":
		Game.send(SimCommand.new("finish_event", {"event_id": _event_id}))
		_event_id = ""
	if Game.sim != null and RealmFlow.active(Game.sim.state):
		_open_realm()
	_refresh_visibility()


func _open_event(event_id: String, path: String) -> void:
	_event_id = event_id
	if _balloon.has_method("open_event"):
		_balloon.call("open_event", event_id, path)


func _on_event_finished(event_id: String) -> void:
	if Game.sim != null and Game.sim.state.pending_fight != "":
		_event_id = event_id
		return
	Game.send(SimCommand.new("finish_event", {"event_id": event_id}))
	_event_id = ""
	_show_toast(tr("ui.toast_loot"))


func _show_toast(text: String) -> void:
	_toast.call("show_text", text)


func _on_return() -> void:
	Game.send(SimCommand.new("karmic_return"))
	_tab = "cultivate"
	_refresh_visibility()


func _on_offline_ok() -> void:
	Game.dismiss_offline()
	_offline.visible = false


func _show_offline() -> void:
	_offline_body.text = ShellChrome.offline_text()
	_offline.visible = true


func _on_save_message(message_key: String) -> void:
	if message_key != "error.save_recovered":
		return
	_offline_body.text = tr(message_key)
	_offline.visible = true
