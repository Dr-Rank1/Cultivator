extends PanelContainer

## Bag grid with filters, sort, and an item sheet.

signal closed
signal alchemy_requested
signal artifacts_requested

var _list: VBoxContainer
var _sheet: Label
var _filter: String = "all"
var _sort_name: bool = true
var _selected: String = ""
var _note: String = ""
var _confirm_sell: bool = false
var _use_btn: Button
var _sell_btn: Button
var _filters: Dictionary[String, Button] = {}


func _ready() -> void:
	visible = false
	clip_contents = true
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var pad: MarginContainer = MarginContainer.new()
	pad.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	pad.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pad.size_flags_vertical = Control.SIZE_EXPAND_FILL
	pad.add_theme_constant_override("margin_left", 36)
	pad.add_theme_constant_override("margin_right", 36)
	pad.add_theme_constant_override("margin_top", 48)
	pad.add_theme_constant_override("margin_bottom", 140)
	add_child(pad)
	var column: VBoxContainer = VBoxContainer.new()
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_theme_constant_override("separation", 10)
	pad.add_child(column)
	column.add_child(InkTheme.label(tr("ui.bag"), 44, InkTheme.INK, true))
	var filters: HBoxContainer = _row(column)
	for kind: String in ["all", "herb", "use", "mat"]:
		_filters[kind] = _add(filters, tr("ui.filter_%s" % kind), _set_filter.bind(kind))
	var tools: HBoxContainer = _row(column)
	_add(tools, tr("ui.sort_name"), _toggle_sort)
	var cost: String = NumberFormat.format(Game.content.item_float("bag_upgrade_stones", 40.0))
	_add(tools, tr("ui.bag_expand") % cost, _expand)
	var clip: Control = Control.new()
	clip.clip_contents = true
	clip.size_flags_vertical = Control.SIZE_EXPAND_FILL
	clip.custom_minimum_size = Vector2(0, 160)
	column.add_child(clip)
	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.clip_contents = true
	clip.add_child(scroll)
	_list = VBoxContainer.new()
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list.add_theme_constant_override("separation", 8)
	scroll.add_child(_list)
	var sheet_panel: PanelContainer = PanelContainer.new()
	sheet_panel.custom_minimum_size = Vector2(0, 128)
	column.add_child(sheet_panel)
	_sheet = InkTheme.label("", 32, InkTheme.INK)
	sheet_panel.add_child(_sheet)
	var actions: HBoxContainer = _row(column)
	_use_btn = _add(actions, tr("ui.use"), _use_selected)
	_sell_btn = _add(actions, "", _sell_selected)
	var links: HBoxContainer = _row(column)
	_add(links, tr("ui.alchemy"), alchemy_requested.emit)
	_add(links, tr("ui.artifacts"), artifacts_requested.emit)
	_add(column, tr("ui.close"), _close)


func _row(column: Control) -> HBoxContainer:
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	column.add_child(row)
	return row


func _add(box: Control, text: String, handler: Callable) -> Button:
	var button: Button = InkTheme.button(text)
	button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	button.set_meta("base_font", 30)
	button.add_theme_font_size_override("font_size", Settings.font_size(30))
	button.pressed.connect(handler)
	box.add_child(button)
	return button


func open() -> void:
	visible = true
	_note = ""
	_confirm_sell = false
	refresh()


func refresh() -> void:
	if Game.sim == null:
		return
	var state: GameState = Game.sim.state
	for child: Node in _list.get_children():
		child.queue_free()
	for kind: String in _filters.keys():
		BrushFrame.style_tab(_filters[kind], kind == _filter)
	var ids: Array[String] = []
	for item_id: String in state.inventory.keys():
		if (
			ItemBag.count(state, item_id) > 0.0
			and Consumables.in_group(Game.content, item_id, _filter)
		):
			ids.append(item_id)
	if _sort_name:
		ids.sort_custom(
			func(x: String, y: String) -> bool:
				return JourneyText.item_name(x) < JourneyText.item_name(y)
		)
	if ids.is_empty():
		_list.add_child(InkTheme.label(tr("ui.bag_empty"), 32, InkTheme.INK_SOFT))
	for item_id: String in ids:
		var count: String = NumberFormat.format(ItemBag.count(state, item_id))
		var mark: String = "● " if item_id == _selected else ""
		var button: Button = InkTheme.button(
			"%s%s  %s" % [mark, JourneyText.item_name(item_id), count]
		)
		button.mouse_filter = Control.MOUSE_FILTER_PASS
		button.pressed.connect(_select.bind(item_id))
		_list.add_child(button)
	var have: float = ItemBag.count(state, _selected)
	if have <= 0.0:
		_selected = ""
	_sheet.text = _sheet_text()
	_use_btn.disabled = _selected == "" or not Consumables.usable(Game.content, _selected)
	_sell_btn.disabled = _selected == ""
	var worth: float = Consumables.sell_value(Game.content, _selected) * have
	_sell_btn.text = (
		tr("ui.sell_confirm") if _confirm_sell else tr("ui.sell") % NumberFormat.format(worth)
	)


func _sheet_text() -> String:
	var state: GameState = Game.sim.state
	var lines: PackedStringArray = PackedStringArray()
	if _note != "":
		lines.append(_note)
	(
		lines
		. append(
			(
				"%s   %s %s   %s %s"
				% [
					(
						tr("ui.bag_slots")
						% [
							NumberFormat.format(ItemBag.slots_used(state)),
							NumberFormat.format(state.bag_capacity)
						]
					),
					tr("item.stones"),
					NumberFormat.format(state.stones),
					tr("ui.toxicity"),
					NumberFormat.format(state.toxicity),
				]
			)
		)
	)
	if _selected == "":
		return "\n".join(lines)
	var item: Dictionary = Game.content.items.get(_selected, {})
	lines.append(JourneyText.item_name(_selected))
	lines.append(JourneyText.item_status(_selected))
	if str(item.get("kind", "")) == "pill" and Consumables.usable(Game.content, _selected):
		var preview: Dictionary = AlchemyFlow.preview_use(state, Game.content, _selected)
		if bool(preview.get("warn", false)):
			lines.append(tr("ui.toxicity_warn"))
		if bool(preview.get("injury_risk", false)):
			lines.append(tr("ui.injury_risk"))
	return "\n".join(lines)


func _set_filter(kind: String) -> void:
	_filter = kind
	_select("")


func _toggle_sort() -> void:
	_sort_name = not _sort_name
	refresh()


func _select(item_id: String) -> void:
	_selected = item_id
	_note = ""
	_confirm_sell = false
	refresh()


func _use_selected() -> void:
	_confirm_sell = false
	var result: SimResult = Game.send(SimCommand.new("use_pill", {"item_id": _selected}))
	_note = tr("ui.used") % JourneyText.item_name(_selected) if result.ok else tr(result.error_key)
	if result.ok:
		Audio.play_ui("pill")
	refresh()


func _sell_selected() -> void:
	if not _confirm_sell:
		_confirm_sell = true
		refresh()
		return
	_confirm_sell = false
	var result: SimResult = Game.send(SimCommand.new("sell_item", {"item_id": _selected}))
	_note = tr(result.error_key)
	if result.ok:
		_note = tr("ui.sold") % NumberFormat.format(float(result.data["stones"]))
	refresh()


func _expand() -> void:
	_confirm_sell = false
	var result: SimResult = Game.send(SimCommand.new("upgrade_bag"))
	_note = "" if result.ok else tr(result.error_key)
	refresh()


func _close() -> void:
	visible = false
	closed.emit()
