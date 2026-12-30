class_name JourneyPanel
extends PanelContainer

## Technique loadout and Spirit Puppet orders, opened from the map.

var _mode: String = "loadout"
var _title: Label
var _status: Label
var _list: VBoxContainer
var _scroll: ScrollContainer
var _error_key: String = ""
var _order: Array[String] = []


func _ready() -> void:
	visible = false
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var pad: MarginContainer = MarginContainer.new()
	add_child(pad)
	ShellChrome.apply_safe_area(self, pad)
	# The tab bar draws above this panel.
	pad.add_theme_constant_override("margin_bottom", 160)
	var column: VBoxContainer = VBoxContainer.new()
	column.add_theme_constant_override("separation", 12)
	pad.add_child(column)
	_title = InkTheme.label("", 48, InkTheme.INK, true)
	column.add_child(_title)
	_status = InkTheme.label("", 32, InkTheme.INK)
	column.add_child(_status)
	_scroll = ScrollContainer.new()
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	column.add_child(_scroll)
	_list = VBoxContainer.new()
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list.add_theme_constant_override("separation", 8)
	_scroll.add_child(_list)
	_button(column, tr("ui.close"), hide)


func open(mode: String) -> void:
	_mode = mode
	_error_key = ""
	# Carried techniques lead, and rows hold still while the panel is open.
	_order = Loadout.active(Game.sim.state, Game.content)
	visible = true
	_scroll.scroll_vertical = 0
	refresh()


func refresh() -> void:
	for child: Node in _list.get_children():
		_list.remove_child(child)
		child.queue_free()
	if _mode == "puppet":
		_build_puppet()
	else:
		_build_loadout()
	if _error_key != "":
		_status.text = tr(_error_key)


func _build_loadout() -> void:
	var state: GameState = Game.sim.state
	var active: Array[String] = Loadout.active(state, Game.content)
	var known: Array[String] = Loadout.known(state, Game.content)
	_title.text = tr("ui.techniques")
	_status.text = (
		tr("ui.loadout_slots")
		% [
			NumberFormat.format(float(active.size())),
			NumberFormat.format(float(Loadout.slots(state, Game.content))),
		]
	)
	_note(tr("ui.loadout_hint"))
	_button(_list, tr("ui.loadout_auto"), _send.bind("auto_loadout", {}))
	for tech_id: String in known:
		if not _order.has(tech_id):
			_order.append(tech_id)
	for tech_id: String in _order:
		var on: bool = active.has(tech_id)
		var text: String = "%s %s" % ["●" if on else "○", JourneyText.technique_title(tech_id)]
		var pick: Button = _button(
			_list, text, _send.bind("toggle_technique", {"technique_id": tech_id})
		)
		BrushFrame.style_tab(pick, on)
		_note(JourneyText.technique(tech_id))
	_heading(tr("ui.loadout_unlearned"))
	for tech_id: String in Game.content.techniques.keys():
		if not known.has(tech_id):
			_note("%s · %s" % [JourneyText.technique_title(tech_id), JourneyText.source(tech_id)])


func _build_puppet() -> void:
	var state: GameState = Game.sim.state
	_title.text = tr("ui.puppet")
	if not SpiritPuppet.unlocked(state, Game.content):
		_status.text = tr("error.puppet_locked")
		_note(tr("ui.puppet_hint"))
		return
	_status.text = tr("ui.puppet_hint")
	var now: Dictionary = SpiritPuppet.order(state)
	_heading(tr("ui.puppet_order"))
	var grid: GridContainer = _grid()
	for order: String in SpiritPuppet.ORDERS:
		_choice(grid, tr("puppet.%s" % order), "order", order, order == str(now["order"]))
	_heading(tr("ui.puppet_region"))
	for region_id: String in SpiritPuppet.regions(state, Game.content):
		var region: Dictionary = Game.content.region(region_id)
		var label: String = tr(str(region.get("name_key", region_id)))
		_choice(_list, label, "region", region_id, region_id == str(now["region"]))
	_heading(tr("ui.puppet_reserve"))
	grid = _grid()
	grid.columns = 3
	for raw: Variant in SpiritPuppet.reserves(Game.content):
		var years: float = float(raw)
		var label: String = tr("ui.puppet_years") % NumberFormat.format(years)
		_choice(grid, label, "reserve", years, is_equal_approx(years, float(now["reserve"])))


func _choice(box: Control, text: String, key: String, value: Variant, on: bool) -> void:
	var pick: Button = _button(
		box, "%s %s" % ["●" if on else "○", text], _send.bind("set_puppet", {key: value})
	)
	BrushFrame.style_tab(pick, on)


func _send(kind: String, payload: Dictionary) -> void:
	var result: SimResult = Game.send(SimCommand.new(kind, payload))
	_error_key = "" if result.ok else result.error_key
	refresh.call_deferred()


func _grid() -> GridContainer:
	var grid: GridContainer = GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	_list.add_child(grid)
	return grid


func _heading(text: String) -> void:
	_list.add_child(InkTheme.label(text, 40, InkTheme.INK, true))


func _note(text: String) -> void:
	_list.add_child(InkTheme.label(text, 28, InkTheme.INK_SOFT))


func _button(box: Control, text: String, handler: Callable) -> Button:
	var button: Button = InkTheme.button(text)
	button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	button.mouse_filter = Control.MOUSE_FILTER_PASS
	button.pressed.connect(handler)
	box.add_child(button)
	return button
