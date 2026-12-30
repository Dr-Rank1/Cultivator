class_name LiveSheet
extends RefCounted

## A bottom sheet that refills when its signature changes.

var body: VBoxContainer
var actions: VBoxContainer
var on_tick: Callable
var _fill: Callable
var _sign: Callable
var _last: String = "?"


static func open(
	title: String, tag: String, fill: Callable, sign: Callable = Callable()
) -> LiveSheet:
	var sheet: LiveSheet = LiveSheet.new()
	sheet.body = SheetHost.main.open(title, tag)
	sheet.actions = SheetHost.main.actions()
	sheet._fill = fill
	sheet._sign = sign
	sheet.body.set_meta("live", sheet)
	Nav.sheets.append(sheet)
	sheet.refresh()
	return sheet


static func refresh_all() -> void:
	var alive: Array[LiveSheet] = []
	for sheet: LiveSheet in Nav.sheets:
		if sheet.alive():
			alive.append(sheet)
	Nav.sheets = alive
	for sheet: LiveSheet in alive:
		sheet.refresh()


func alive() -> bool:
	return is_instance_valid(body) and body.is_inside_tree() and not body.has_meta("gone")


func refresh() -> void:
	if not alive():
		return
	var next: String = str(_sign.call()) if _sign.is_valid() else ""
	if next != _last:
		_last = next
		on_tick = Callable()
		Kit.clear(body)
		Kit.clear(actions)
		_fill.call(self)
	if on_tick.is_valid():
		on_tick.call()


func rebuild() -> void:
	_last = "?"
	refresh()


func add(node: Control) -> void:
	body.add_child(node)


func act(node: Control) -> void:
	actions.add_child(node)


func close() -> void:
	if alive():
		body.set_meta("gone", true)
		if SheetHost.main.body() == body:
			SheetHost.main.close()
