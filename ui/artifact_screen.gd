extends PanelContainer

## Artifact slots, comparison deltas, refine, dismantle, upgrade.

signal closed

var _body: RichTextLabel
var _list: VBoxContainer
var _selected: String = ""
var _element: String = "wood"
var _equip_btn: Button
var _refine_btn: Button
var _element_btn: Button
var _error_key: String = ""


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
	column.add_child(InkTheme.label(tr("ui.artifacts"), 44, InkTheme.INK, true))
	_body = RichTextLabel.new()
	_body.bbcode_enabled = true
	_body.fit_content = true
	_body.scroll_active = false
	_body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_body.add_theme_font_size_override("normal_font_size", 32)
	_body.add_theme_color_override("default_color", InkTheme.INK)
	var font: Font = InkTheme.ui_font()
	if font != null:
		_body.add_theme_font_override("normal_font", font)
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
	_body.custom_minimum_size = Vector2(0, 200)
	_body.fit_content = true
	column.add_child(_body)
	var grid: GridContainer = GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	column.add_child(grid)
	_equip_btn = _add_action(grid, tr("ui.equip"), _equip)
	_add_action(grid, tr("ui.dismantle"), _dismantle)
	_element_btn = _add_action(grid, "", _next_element)
	_refine_btn = _add_action(grid, tr("ui.refine"), _refine)
	var cost: String = NumberFormat.format(Game.content.item_float("upgrade_stones", 25.0))
	_add_action(column, tr("ui.upgrade_cost") % cost, _upgrade)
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
	for row_raw: Variant in Game.sim.state.owned_artifacts:
		if typeof(row_raw) != TYPE_DICTIONARY:
			continue
		var row: Dictionary = row_raw
		var def: Dictionary = Game.content.artifacts.get(str(row.get("def_id", "")), {})
		var uid: String = str(row.get("uid", ""))
		var text: String = (
			"%s · %s"
			% [tr(str(def.get("name_key", ""))), tr("rarity.%s" % str(row.get("rarity", "mortal")))]
		)
		if Game.sim.state.equipped.values().has(uid):
			text += " · " + tr("ui.equipped")
		var button: Button = InkTheme.button(("● " if uid == _selected else "") + text)
		button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		button.mouse_filter = Control.MOUSE_FILTER_PASS
		button.pressed.connect(_select.bind(uid))
		_list.add_child(button)
	if Game.sim.state.owned_artifacts.is_empty():
		_list.add_child(InkTheme.label(tr("ui.no_artifacts"), 32, InkTheme.INK_SOFT))
	var worn: bool = _selected != "" and Game.sim.state.equipped.values().has(_selected)
	_equip_btn.text = tr("ui.unequip" if worn else "ui.equip")
	var element: String = "%s %s" % [InkTheme.element_glyph(_element), tr("element.%s" % _element)]
	_element_btn.text = tr("ui.inlay_element") % element
	_refine_btn.text = tr("ui.refine_with") % tr("element.%s" % _element)
	_body.text = _compare_text()
	if _error_key != "":
		_body.text = "[color=#B23A2F]%s[/color]\n%s" % [tr(_error_key), _body.text]


func _compare_text() -> String:
	var now: Dictionary = _totals()
	var lines: PackedStringArray = PackedStringArray()
	lines.append("%s %s" % [tr("ui.qi_per_second"), NumberFormat.format(float(now.get("qi", 0.0)))])
	if _selected == "":
		return "\n".join(lines)
	var inst: Dictionary = ArtifactFlow.find(Game.sim.state, _selected)
	var def: Dictionary = Game.content.artifacts.get(str(inst.get("def_id", "")), {})
	(
		lines
		. append(
			(
				"%s · %s · %s"
				% [
					tr(str(def.get("name_key", ""))),
					tr("ui.slot_%s" % str(def.get("slot", ""))),
					tr("rarity.%s" % str(inst.get("rarity", "mortal"))),
				]
			)
		)
	)
	var inlays: Array = inst.get("inlays", [])
	if not inlays.is_empty():
		var marks: PackedStringArray = PackedStringArray()
		for raw: Variant in inlays:
			marks.append(InkTheme.element_glyph(str(raw)))
		lines.append(tr("ui.inlays") % " ".join(marks))
		var bonus: String = JourneyText.pct(Game.content.item_float("inlay_elem_bonus", 0.08))
		lines.append(tr("ui.inlay_hint") % [tr("element.%s" % str(def.get("element", ""))), bonus])
	var next: Dictionary = _totals_if_equipped(_selected)
	lines.append(_delta_line(tr("ui.qi_per_second"), now, next, "qi", false))
	lines.append(_delta_line(tr("ui.atk"), now, next, "atk", false))
	lines.append(_delta_line(tr("ui.hp"), now, next, "hp", false))
	lines.append(_delta_line(tr("ui.cooldown"), now, next, "cooldown", true))
	return "\n".join(lines)


func _delta_line(
	label: String, now: Dictionary, next: Dictionary, key: String, lower_better: bool
) -> String:
	var delta: float = float(next.get(key, 0.0)) - float(now.get(key, 0.0))
	var better: bool = delta < 0.0 if lower_better else delta > 0.0
	var worse: bool = delta > 0.0 if lower_better else delta < 0.0
	var color: String = "#4A453C"
	if better:
		color = "#386E58"
	elif worse:
		color = "#B23A2F"
	var sign_text: String = "+" if delta > 0.0 else ""
	return "%s [color=%s]%s%s[/color]" % [label, color, sign_text, NumberFormat.format(delta)]


func _totals() -> Dictionary:
	var stack: ModifierStack = ItemMods.from_state(Game.sim.state, Game.content)
	return {
		"qi": Game.sim.qi_per_second(),
		"atk": stack.total("atk", Game.content.combat_float("player_atk", 18.0)),
		"hp": stack.total("hp", Game.content.combat_float("player_hp", 120.0)),
		"cooldown": stack.total("cooldown", 1.0),
	}


func _totals_if_equipped(uid: String) -> Dictionary:
	var state: GameState = Game.sim.state
	var inst: Dictionary = ArtifactFlow.find(state, uid)
	var def: Dictionary = Game.content.artifacts.get(str(inst.get("def_id", "")), {})
	var slot: String = str(def.get("slot", ""))
	var saved: Dictionary = state.equipped.duplicate()
	state.equipped[slot] = uid
	var totals: Dictionary = _totals()
	state.equipped = saved
	return totals


func _add_action(box: Control, text: String, handler: Callable) -> Button:
	var button: Button = InkTheme.button(text)
	button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	button.set_meta("base_font", 32)
	button.add_theme_font_size_override("font_size", Settings.font_size(32))
	button.pressed.connect(handler)
	box.add_child(button)
	return button


func _def() -> Dictionary:
	var inst: Dictionary = ArtifactFlow.find(Game.sim.state, _selected)
	return Game.content.artifacts.get(str(inst.get("def_id", "")), {})


func _select(uid: String) -> void:
	_selected = uid
	_error_key = ""
	_element = str(_def().get("element", Game.sim.state.root_primary))
	refresh()


func _next_element() -> void:
	var at: int = CombatMath.ELEMENTS.find(_element)
	_element = CombatMath.ELEMENTS[(at + 1) % CombatMath.ELEMENTS.size()]
	refresh()


func _send(kind: String, payload: Dictionary) -> void:
	if _selected == "":
		return
	payload["uid"] = _selected
	var result: SimResult = Game.send(SimCommand.new(kind, payload))
	_error_key = "" if result.ok else result.error_key
	refresh()


func _equip() -> void:
	if _selected != "" and Game.sim.state.equipped.values().has(_selected):
		_send("unequip_artifact", {"slot": str(_def().get("slot", ""))})
	else:
		_send("equip_artifact", {})


func _refine() -> void:
	var inst: Dictionary = ArtifactFlow.find(Game.sim.state, _selected)
	_send(
		"refine_artifact", {"index": ArtifactFlow.free_inlay(inst, _element), "element": _element}
	)


func _upgrade() -> void:
	_send("upgrade_artifact", {})


func _dismantle() -> void:
	_send("dismantle_artifact", {})
	_selected = ""
	refresh()


func _close() -> void:
	visible = false
	closed.emit()
