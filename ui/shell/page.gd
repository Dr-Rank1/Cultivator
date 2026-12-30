class_name Page
extends Control

## Base for every screen. Rebuilds only when its signature changes.

var arg: String = ""
var body: VBoxContainer
var list: VBoxContainer
var foot: VBoxContainer
var _sign: String = "?"
var _later: Array[Callable] = []


func _ready() -> void:
	Kit.fill(self)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	body = Kit.col([], 16)
	body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var frame: Control = Kit.fill(Kit.pad(body, 32, 16, 32))
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(frame)
	set_process(false)
	build()
	refresh()


func build() -> void:
	pass


## Changes to this string rebuild the page.
func signature() -> String:
	return ""


func fill() -> void:
	pass


## Cheap per-second update for timers and bars.
func tick() -> void:
	pass


func focus(_target: String) -> void:
	pass


func refresh() -> void:
	var next: String = signature()
	if next != _sign:
		_sign = next
		_later.clear()
		if list != null:
			Kit.clear(list)
			Kit.clear(foot)
		fill()
	tick()


## Adds the first rows now and the rest over later frames, keeping scroll position.
func rows(ids: Array, make: Callable) -> void:
	var now: int = int(Look.tune("rows_now"))
	var scroller: ScrollContainer = list.get_parent().get_parent()
	if scroller.scroll_vertical > 0:
		now = ids.size()
	for i: int in ids.size():
		if i < now:
			list.add_child(make.call(ids[i]))
		else:
			_later.append(make.bind(ids[i]))
	set_process(not _later.is_empty())


func _process(_delta: float) -> void:
	for _i: int in mini(2, _later.size()):
		list.add_child(_later.pop_front().call())
	set_process(not _later.is_empty())


func rebuild() -> void:
	_sign = "?"
	refresh()


func st() -> GameState:
	return Game.sim.state


func db() -> ContentDB:
	return Game.content


func backdrop(file: String, dim: float = 0.5) -> TextureRect:
	var art: TextureRect = Ui.cover(Look.night(file))
	add_child(art)
	move_child(art, 0)
	var veil: ColorRect = Ui.veil(Tokens.c("ink-night", dim))
	add_child(veil)
	move_child(veil, 1)
	return art


func header(title: String, extra: Control = null) -> HBoxContainer:
	var back: FeelButton = FeelButton.round_icon("prev", tr("ui.back"), Nav.back, 96, false)
	back.cue = "back"
	var row: HBoxContainer = Kit.row([back, Kit.label(title, "LabelTitle")])
	if extra != null:
		row.add_child(extra)
	body.add_child(row)
	return row


func scroller() -> VBoxContainer:
	list = Kit.col([], 16)
	var area: KineticScroll = Kit.scroll(Kit.pad(list, 0, 8, 40))
	area.soften()
	body.add_child(area)
	footer()
	return list


func footer() -> VBoxContainer:
	foot = Kit.col([], 16)
	body.add_child(foot)
	return foot
