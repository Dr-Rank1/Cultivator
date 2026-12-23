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
	var filters: HBoxContainer = HBoxContainer.new()
	filters.add_theme_constant_override("separation", 8)
	column.add_child(filters)
	for kind: String in ["all", "herb", "pill", "ore"]:
		var button: Button = InkTheme.button(tr("ui.filter_%s" % kind))
		button.pressed.connect(_set_filter.bind(kind))
		filters.add_child(button)
	var sort_btn: Button = InkTheme.button(tr("ui.sort_name"))
	sort_btn.pressed.connect(_toggle_sort)
	column.add_child(sort_btn)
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
	var use_btn: Button = InkTheme.button(tr("ui.use_pill"))
	use_btn.pressed.connect(_use_selected)
	column.add_child(use_btn)
	var alchemy: Button = InkTheme.button(tr("ui.alchemy"))
	alchemy.pressed.connect(func() -> void: alchemy_requested.emit())
	column.add_child(alchemy)
	var artifacts: Button = InkTheme.button(tr("ui.artifacts"))
	artifacts.pressed.connect(func() -> void: artifacts_requested.emit())
	column.add_child(artifacts)
	var close_btn: Button = InkTheme.button(tr("ui.close"))
	close_btn.pressed.connect(_close)
	column.add_child(close_btn)


func open() -> void:
	visible = true
	refresh()


func refresh() -> void:
	if Game.sim == null:
		return
	for child: Node in _list.get_children():
		child.queue_free()
	var ids: Array[String] = []
	for item_id: String in Game.sim.state.inventory.keys():
		if float(Game.sim.state.inventory[item_id]) <= 0.0:
			continue
		var item: Dictionary = Game.content.items.get(item_id, {})
		if _filter != "all" and str(item.get("kind", "")) != _filter:
			continue
		ids.append(item_id)
	if _sort_name:
		ids.sort()
	for item_id: String in ids:
		var item: Dictionary = Game.content.items.get(item_id, {})
		var count: float = ItemBag.count(Game.sim.state, item_id)
		var button: Button = InkTheme.button(
			"%s  %s" % [tr(str(item.get("name_key", item_id))), NumberFormat.format(count)]
		)
		button.pressed.connect(_select.bind(item_id))
		_list.add_child(button)
	_sheet.text = _sheet_text()


func _sheet_text() -> String:
	if _selected == "":
		return "%s %s" % [tr("ui.toxicity"), NumberFormat.format(Game.sim.state.toxicity)]
	var item: Dictionary = Game.content.items.get(_selected, {})
	var preview: Dictionary = AlchemyFlow.preview_use(Game.sim.state, Game.content, _selected)
	var lines: PackedStringArray = PackedStringArray()
	lines.append(tr(str(item.get("name_key", _selected))))
	lines.append("%s %s" % [tr("ui.toxicity"), NumberFormat.format(Game.sim.state.toxicity)])
	if str(item.get("kind", "")) == "pill":
		lines.append(
			(
				"%s %s"
				% [tr("ui.predicted"), NumberFormat.format(float(preview.get("predicted", 0.0)))]
			)
		)
		if bool(preview.get("warn", false)):
			lines.append(tr("ui.toxicity_warn"))
		if bool(preview.get("injury_risk", false)):
			lines.append(tr("ui.injury_risk"))
	return "\n".join(lines)


func _set_filter(kind: String) -> void:
	_filter = kind
	refresh()


func _toggle_sort() -> void:
	_sort_name = not _sort_name
	refresh()


func _select(item_id: String) -> void:
	_selected = item_id
	refresh()


func _use_selected() -> void:
	if _selected == "":
		return
	var result: SimResult = Game.send(SimCommand.new("use_pill", {"item_id": _selected}))
	_sheet.text = tr(result.error_key) if not result.ok else _sheet_text()
	refresh()


func _close() -> void:
	visible = false
	closed.emit()
