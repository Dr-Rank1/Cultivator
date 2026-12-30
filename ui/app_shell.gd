extends Control

## Fixed HUD and tab bar around one page at a time, with sheets and ceremonies above.

const TABS: Array[String] = ["cultivate", "adventure", "cave", "sect", "dao"]

var hud: Hud
var tabs: TabBarGame
var page: Page
var page_id: String = ""
var stage: Control
var overlay: Control
var director: CeremonyDirector
var history: Array[String] = []
var event_id: String = ""
var _frame: VBoxContainer
var _holder: Control
var _ticks: int = 0
var _wipe: InkWipe


func _ready() -> void:
	Kit.fill(self)
	theme = Kit.theme()
	Nav.shell = self
	Nav.welcome = GameSession.welcome
	add_child(Ui.veil(Tokens.c("ink-night")))
	stage = Ui.area()
	add_child(Kit.fill(stage))
	Feel.shake_target = stage
	var safe: MarginContainer = Kit.pad(Kit.col([], 0))
	_frame = safe.get_child(0)
	safe.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage.add_child(Kit.fill(safe))
	ShellFlow.inset(self, safe)
	hud = Hud.new()
	hud.z_index = 2
	_frame.add_child(hud)
	_holder = Ui.area()
	_frame.add_child(_holder)
	tabs = TabBarGame.new(TABS)
	tabs.z_index = 2
	tabs.picked.connect(func(id: String) -> void: go(id))
	_frame.add_child(tabs)
	_frame.visible = false
	add_child(SheetHost.new())
	director = CeremonyDirector.new()
	add_child(director)
	director.finished.connect(func(_kind: String) -> void: refresh())
	_wipe = InkWipe.new()
	add_child(_wipe)
	EventBus.sim_event.connect(_on_event)
	EventBus.save_message.connect(func(key: String) -> void: Feel.toast(tr(key), "error"))
	Audio.play_music("explore")
	Audio.play_ambient("misty_woods")
	pace(false)
	show_overlay("shell/title_page")


func _exit_tree() -> void:
	if Nav.shell == self:
		Nav.shell = null
	Nav.sheets.clear()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		back()


func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		back()


func pace(fast: bool) -> void:
	Engine.max_fps = 60 if fast else 30
	OS.low_processor_usage_mode = false


## Enters the game from the title or a new life.
func enter() -> void:
	close_overlay()
	if not Game.sim.state.life_started:
		show_overlay("shell/new_life_page")
		return
	GameSession.refresh_mandates()
	_frame.visible = true
	history.clear()
	go("cultivate")
	if Game.tribulation != null:
		trial()
	elif RealmFlow.active(Game.sim.state):
		go("realm")
	elif Game.sim.state.pending_fight != "":
		fight(Game.sim.state.pending_fight)


func go(id: String, arg: String = "") -> void:
	Nav.close_all()
	if id == page_id and page != null:
		page.focus(arg)
		return
	if id in TABS:
		history.clear()
		tabs.light(id)
	elif page_id != "":
		var at: int = history.find(id)
		if at >= 0:
			history.resize(at)
		else:
			history.append(page_id)
	_open(id, arg)


func _open(id: String, arg: String) -> void:
	if page != null:
		_holder.remove_child(page)
		page.queue_free()
	pace(false)
	page_id = id
	page = (load("res://ui/%s.gd" % Nav.PAGES[id]) as GDScript).new()
	page.arg = arg
	Nav.dots = Claims.dots(Game.sim.state, Game.content)
	_holder.add_child(page)
	_wipe.play()
	refresh()
	if arg != "":
		page.focus.call_deferred(arg)


func refresh() -> void:
	if page == null or not _frame.visible:
		return
	var state: GameState = Game.sim.state
	if not state.life_started:
		return
	Nav.dots = Claims.dots(state, Game.content)
	for id: String in TABS:
		tabs.lock(id, Nav.lock(id))
		tabs.set_dot(id, Nav.dot(id))
	hud.refresh()
	page.refresh()
	LiveSheet.refresh_all()
	if state.dead and overlay == null:
		ShellFlow.death()


func rebuild() -> void:
	var id: String = page_id
	if id == "" or overlay != null:
		return
	var keep: Array[String] = history.duplicate()
	var fresh: Hud = Hud.new()
	fresh.z_index = 2
	_frame.add_child(fresh)
	_frame.move_child(fresh, 0)
	hud.queue_free()
	hud = fresh
	var keep_tab: String = tabs.active
	var bar: TabBarGame = TabBarGame.new(TABS)
	bar.z_index = 2
	bar.picked.connect(func(tab: String) -> void: go(tab))
	_frame.add_child(bar)
	_frame.remove_child(tabs)
	tabs.queue_free()
	tabs = bar
	tabs.light(keep_tab)
	_open(id, "")
	history = keep
	ShellChrome.refresh_fonts(self)


func show_overlay(path: String) -> Control:
	close_overlay()
	overlay = (load("res://ui/%s.gd" % path) as GDScript).new()
	stage.add_child(overlay)
	_frame.visible = false
	_wipe.play()
	return overlay


func close_overlay() -> void:
	if overlay != null:
		stage.remove_child(overlay)
		overlay.queue_free()
		overlay = null
	_frame.visible = page != null


func reset() -> void:
	Nav.close_all()
	director.clear()
	director.hold(false)
	if page != null:
		page.queue_free()
		page = null
	page_id = ""
	event_id = ""
	Nav.welcome = {}
	enter()


func fight(enemy_id: String) -> void:
	Nav.close_all()
	Game.start_duel(enemy_id)
	director.hold(true)
	pace(true)
	show_overlay("combat/duel_view")


func fight_over() -> void:
	Game.end_duel()
	close_overlay()
	pace(false)
	director.hold(false)
	if event_id != "":
		Game.send(SimCommand.new("finish_event", {"event_id": event_id}))
		event_id = ""
	if RealmFlow.active(Game.sim.state) and page_id != "realm":
		go("realm")
	_wipe.play()
	refresh()


func event(id: String, path: String) -> void:
	Nav.close_all()
	event_id = id
	var view: Control = (load("res://ui/world/event_view.gd") as GDScript).new()
	view.set("event_id", id)
	view.set("path", path)
	overlay = view
	stage.add_child(view)
	_wipe.play()


func event_over() -> void:
	var id: String = event_id
	close_overlay()
	if Game.sim.state.pending_fight != "":
		fight(Game.sim.state.pending_fight)
		return
	event_id = ""
	Game.send(SimCommand.new("finish_event", {"event_id": id}))
	refresh()


func trial() -> void:
	Nav.close_all()
	director.hold(true)
	pace(true)
	show_overlay("combat/trial_view")


func trial_over() -> void:
	var from_id: String = Game.sim.state.realm_id
	var insight: int = Game.sim.state.tribulation_insight
	Game.finish_tribulation()
	close_overlay()
	pace(false)
	go("cultivate")
	Nav.celebrate(Moments.trial(from_id, insight))
	director.hold(false)
	refresh()


func fly_to_bag() -> void:
	if _frame.visible and page != null:
		Feel.fly_currency(page, hud.bag, "treasure", 5)


func back() -> void:
	ShellFlow.back(self)


func _on_event(event: SimEvent) -> void:
	if event.kind == "tick":
		_ticks += 1
		if page != null and _frame.visible:
			if page.has_method("pulse"):
				page.call("pulse")
			if _ticks % int(Look.tune("refresh_ticks")) == 0:
				refresh()
		return
	Moments.on_event(event)
	if event.kind == "offline_applied" or event.kind == "natural_death":
		refresh.call_deferred()
