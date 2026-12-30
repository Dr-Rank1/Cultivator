extends ScrollContainer

## Vertical ink map for regions and nodes.

signal fight_requested(enemy_id: String)
signal event_requested(event_id: String, path: String)
signal toast_requested(text: String)
signal realm_requested

var _column: VBoxContainer
var _sheet: PanelContainer
var _sheet_title: Label
var _sheet_body: Label
var _explore: Button
var _selected: String = ""
var _wander: Button
var _meta: Label
var _node_buttons: Dictionary = {}
var _journey: JourneyPanel


func _ready() -> void:
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_column = VBoxContainer.new()
	_column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_column.add_theme_constant_override("separation", 10)
	add_child(_column)
	_column.add_child(InkTheme.label(tr("ui.adventure"), 48, InkTheme.INK, true))
	_column.add_child(ShellChrome.banner("misty_woods"))
	_meta = InkTheme.label("", 32, InkTheme.INK_SOFT)
	_column.add_child(_meta)
	_wander = InkTheme.button(tr("ui.wander"))
	_wander.pressed.connect(_on_wander)
	_column.add_child(_wander)
	var realm: Button = InkTheme.button(tr("ui.secret_realm"))
	realm.pressed.connect(func() -> void: realm_requested.emit())
	_column.add_child(realm)
	_journey = JourneyPanel.new()
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	_column.add_child(row)
	for pair: Array in [["ui.techniques", "loadout"], ["ui.puppet", "puppet"]]:
		var open: Button = InkTheme.button(tr(str(pair[0])))
		open.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		open.pressed.connect(_journey.open.bind(str(pair[1])))
		row.add_child(open)
	_build_map()
	_sheet = PanelContainer.new()
	_sheet.visible = false
	_sheet.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var pad: MarginContainer = MarginContainer.new()
	pad.add_theme_constant_override("margin_left", 48)
	pad.add_theme_constant_override("margin_right", 48)
	pad.add_theme_constant_override("margin_top", 240)
	pad.add_theme_constant_override("margin_bottom", 240)
	_sheet.add_child(pad)
	var box: VBoxContainer = VBoxContainer.new()
	box.add_theme_constant_override("separation", 16)
	pad.add_child(box)
	_sheet_title = InkTheme.label("", 40, InkTheme.INK, true)
	box.add_child(_sheet_title)
	_sheet_body = InkTheme.label("", 32, InkTheme.INK_SOFT)
	box.add_child(_sheet_body)
	_explore = InkTheme.button(tr("ui.explore"))
	_explore.pressed.connect(_on_explore)
	box.add_child(_explore)
	var close: Button = InkTheme.button(tr("ui.close"))
	close.pressed.connect(func() -> void: _sheet.visible = false)
	box.add_child(close)
	call_deferred("_attach_sheet")


func _attach_sheet() -> void:
	var host: Node = self
	while host.get_parent() is Control:
		host = host.get_parent()
	if _sheet.get_parent() == null:
		host.add_child(_sheet)
		host.add_child(_journey)


func refresh() -> void:
	if Game.sim == null:
		return
	_meta.text = (
		"%s %s    %s %s"
		% [
			tr("ui.karma"),
			NumberFormat.format(Game.sim.state.karma),
			tr("ui.dao_heart"),
			NumberFormat.format(Game.sim.state.dao_heart),
		]
	)
	_wander.text = tr("ui.wander_on") if Game.sim.state.wander_on else tr("ui.wander")
	for node_id: String in _node_buttons.keys():
		var button: Button = _node_buttons[node_id]
		var node: Dictionary = Game.content.nodes.get(node_id, {})
		var region_id: String = str(node.get("region_id", ""))
		button.disabled = not WorldMath.region_unlocked(Game.sim.state, Game.content, region_id)


func _build_map() -> void:
	for region_id: String in Game.content.region_order:
		var region: Dictionary = Game.content.region(region_id)
		_column.add_child(
			InkTheme.label(tr(str(region.get("name_key", region_id))), 40, InkTheme.INK, true)
		)
		var nodes: Variant = region.get("nodes", [])
		if typeof(nodes) != TYPE_ARRAY:
			continue
		for node_raw: Variant in nodes:
			var node_id: String = str(node_raw)
			var node: Dictionary = Game.content.nodes.get(node_id, {})
			var button: Button = InkTheme.button(tr(str(node.get("name_key", node_id))))
			button.pressed.connect(_open_sheet.bind(node_id))
			_node_buttons[node_id] = button
			_column.add_child(button)


func sheet_open() -> bool:
	return _sheet != null and (_sheet.visible or _journey.visible)


func close_sheet() -> void:
	if _sheet != null:
		_sheet.visible = false
		_journey.visible = false


func _open_sheet(node_id: String) -> void:
	_selected = node_id
	var node: Dictionary = Game.content.nodes.get(node_id, {})
	_sheet_title.text = tr(str(node.get("name_key", node_id)))
	var block: String = WorldMath.block_key(Game.sim.state, Game.content, node_id)
	_sheet_body.text = tr(block) if block != "" else tr("ui.node_ready")
	var detail: String = JourneyText.node(node_id)
	if detail != "":
		_sheet_body.text += "\n\n" + detail
	_explore.disabled = block != ""
	_sheet.visible = true


func _on_explore() -> void:
	_sheet.visible = false
	var result: SimResult = Game.send(SimCommand.new("explore_node", {"node_id": _selected}))
	if not result.ok:
		toast_requested.emit(tr(result.error_key))
		return
	var action: String = str(result.data.get("action", ""))
	if action == "fight":
		fight_requested.emit(str(result.data.get("enemy_id", "")))
	elif action == "event":
		event_requested.emit(str(result.data.get("event_id", "")), str(result.data.get("file", "")))
	else:
		var found: PackedStringArray = JourneyText.loot(result.data)
		toast_requested.emit(tr("ui.toast_loot") if found.is_empty() else "\n".join(found))
	refresh()


func _on_wander() -> void:
	var enabled: bool = not Game.sim.state.wander_on
	Game.send(SimCommand.new("set_wander", {"enabled": enabled}))
	refresh()
