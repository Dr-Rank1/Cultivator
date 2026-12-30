extends Control

## Portrait shell: new life, cultivate, sealed tabs, death, and offline summary.

var _new_life: ScrollContainer
var _cultivate: ScrollContainer
var _sealed: ScrollContainer
var _tutorial: PanelContainer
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
	ShellChrome.add_paper(self)
	Audio.play_music("explore")
	Audio.play_ambient("misty_woods")
	_margin = MarginContainer.new()
	_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_margin)
	ShellChrome.apply_safe_area(self, _margin)
	_column = VBoxContainer.new()
	_column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_column.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_column.add_theme_constant_override("separation", 12)
	_margin.add_child(_column)
	_new_life = ScrollContainer.new()
	_new_life.set_script(load("res://ui/new_life_screen.gd"))
	_new_life.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_column.add_child(_new_life)
	_cultivate = ScrollContainer.new()
	_cultivate.set_script(load("res://ui/cultivate_screen.gd"))
	_column.add_child(_cultivate)
	_tabs = ShellChrome.add_tabs(_column, _on_tab)
	_death = ShellChrome.overlay(
		self, tr("ui.death_title"), tr("ui.death_body"), tr("ui.karmic_return"), _on_return
	)
	_offline = ShellChrome.overlay(
		self, tr("ui.offline_title"), "", tr("ui.offline_ok"), _on_offline_ok
	)
	_offline_body = _offline.get_node("Pad/Box/Body") as Label
	_toast = ShellBoot.panel(self, "res://ui/result_toast.gd")
	_tutorial = ShellChrome.attach_tutorial(self)
	_new_life.connect("began", _refresh_visibility)
	_cultivate.connect("training_requested", _set_training.bind(true))
	_cultivate.connect("settings_requested", _open_settings)
	_cultivate.connect("tribulation_requested", _open_prep)
	_cultivate.connect("bag_requested", _open_item.bind("bag"))
	_cultivate.connect("alchemy_requested", _open_item.bind("alchemy"))
	_cultivate.connect("artifacts_requested", _open_item.bind("artifacts"))
	EventBus.save_message.connect(_on_save_message)
	EventBus.sim_event.connect(_on_sim_event)
	_refresh_visibility()
	if Game.sim != null and RealmFlow.in_fight(Game.sim.state):
		_open_realm()
	if Game.show_offline:
		_show_offline()


func _process(_delta: float) -> void:
	if _cultivate.visible and _cultivate.has_method("refresh"):
		_cultivate.call("refresh")
	if _tutorial != null:
		_tutorial.call("refresh")
	if Game.sim != null and not Game.sim.state.life_started and _tabs.get_parent().visible:
		_refresh_visibility()
	ShellChrome.refresh_tab(_adventure)
	ShellChrome.refresh_tab(_cave)
	ShellChrome.refresh_tab(_sect)
	if _alchemy != null and _alchemy.visible and _alchemy.has_method("refresh"):
		_alchemy.call("refresh")
	if Game.tribulation != null and (_tribulation == null or not _tribulation.visible):
		_start_tribulation()
	_death.visible = (
		Game.sim != null and Game.sim.state.dead and (_combat == null or not _combat.visible)
	)
	if Game.show_offline and _offline != null and not _offline.visible:
		_show_offline()
	if AccessibilityServer.is_supported():
		InkTheme.sync_access(self)


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		BackNav.handle(self)


func _on_tab(tab_id: String) -> void:
	_ensure_tab(tab_id)
	_tab = tab_id
	InkFx.wipe(self)
	_refresh_visibility()


func _refresh_visibility() -> void:
	var started: bool = Game.sim != null and Game.sim.state.life_started
	var fighting: bool = _combat != null and _combat.visible
	var training: bool = _training != null and _training.visible
	var trial: bool = _tribulation != null and _tribulation.visible
	_new_life.visible = not started
	var realm_open: bool = _realm != null and _realm.visible
	ShellChrome.show_tabs(
		_tabs, started and not fighting and not training and not trial and not realm_open, _tab
	)
	_cultivate.visible = (
		started and _tab == "cultivate" and not fighting and not training and not trial
	)
	var idle: bool = started and not fighting and not training and not trial
	ShellChrome.show_tab(_adventure, idle and _tab == "adventure")
	ShellChrome.show_tab(_cave, idle and _tab == "cave")
	ShellChrome.show_tab(_sect, idle and _tab == "sect")
	ShellChrome.show_tab(_sealed, idle and _tab == "dao")
	if _training != null:
		_training.visible = started and training and not fighting and not trial
	if _combat != null:
		_combat.visible = fighting
	_margin.visible = not fighting and not trial
	if _sealed != null and _sealed.visible and _sealed.has_method("refresh"):
		_sealed.call("refresh")
	if _new_life.has_method("refresh"):
		_new_life.call("refresh")
	_death.visible = Game.sim != null and Game.sim.state.dead and not fighting
	ShellChrome.pace(fighting)


func _open_prep() -> void:
	_ensure_prep()
	_prep.call("open")


func _close_prep() -> void:
	_prep.visible = false


func _start_tribulation() -> void:
	_ensure_prep()
	_ensure_tribulation()
	_prep.visible = false
	_tribulation.visible = true
	_tribulation.call("begin_trial")
	_refresh_visibility()


func _close_tribulation() -> void:
	_tribulation.visible = false
	_refresh_visibility()


func _set_training(shown: bool) -> void:
	_ensure_training()
	_training.visible = shown
	_refresh_visibility()


func _open_settings() -> void:
	if _settings == null:
		_settings = ShellBoot.panel(self, "res://ui/settings_panel.gd")
	_settings.call("open")


func _open_realm() -> void:
	_ensure_realm()
	_realm.call("open")
	_refresh_visibility()


func _open_item(which: String) -> void:
	_ensure_items()
	ShellChrome.open_item(which, _bag, _alchemy, _artifacts)


func _start_fight(enemy_id: String) -> void:
	Game.start_duel(enemy_id)
	_ensure_combat()
	if _training != null:
		_training.visible = false
	if _realm != null:
		_realm.visible = false
	_combat.visible = true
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
	_ensure_balloon()
	_event_id = event_id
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


func _on_sim_event(event: SimEvent) -> void:
	var text: String = ShellChrome.achievement_toast(event)
	if text != "":
		_show_toast(text)


func _on_save_message(message_key: String) -> void:
	if message_key != "error.save_recovered":
		return
	_offline_body.text = tr(message_key)
	_offline.visible = true


func _ensure_tab(tab_id: String) -> void:
	ShellBoot.ensure(self, tab_id)


func _ensure_training() -> void:
	ShellBoot.ensure(self, "training")


func _ensure_combat() -> void:
	ShellBoot.ensure(self, "combat")


func _ensure_prep() -> void:
	ShellBoot.ensure(self, "prep")


func _ensure_tribulation() -> void:
	ShellBoot.ensure(self, "tribulation")


func _ensure_items() -> void:
	ShellBoot.ensure(self, "items")


func _ensure_realm() -> void:
	ShellBoot.ensure(self, "realm")


func _ensure_balloon() -> void:
	ShellBoot.ensure(self, "balloon")
