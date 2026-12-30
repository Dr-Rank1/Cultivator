extends ScrollContainer

## New life: root reveal, rerolls, name, and origin.

signal began

var _tier: Label
var _weights: Label
var _rerolls: Label
var _name: LineEdit
var _origin_blurb: Label
var _error: Label
var _panel: PanelContainer
var _chosen_origin: String = ""
var _last_life: Label
var _origin_buttons: Dictionary[String, Button] = {}
var _col: VBoxContainer


func _ready() -> void:
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_col = VBoxContainer.new()
	_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_col.add_theme_constant_override("separation", 16)
	add_child(_col)
	var title: Label = InkTheme.label(tr("ui.new_life"), 52, InkTheme.INK, true)
	_col.add_child(title)
	_last_life = InkTheme.label("", 32, InkTheme.INK_SOFT)
	_last_life.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_col.add_child(_last_life)
	_panel = PanelContainer.new()
	_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_col.add_child(_panel)
	var root_box: VBoxContainer = VBoxContainer.new()
	root_box.add_theme_constant_override("separation", 8)
	_panel.add_child(root_box)
	root_box.add_child(InkTheme.label(tr("ui.root_reveal"), 32, InkTheme.INK_SOFT))
	_tier = InkTheme.label("", 44, InkTheme.INK, true)
	root_box.add_child(_tier)
	_weights = InkTheme.label("", 32, InkTheme.INK)
	root_box.add_child(_weights)
	_rerolls = InkTheme.label("", 32, InkTheme.INK_SOFT)
	_col.add_child(_rerolls)
	var reroll: Button = InkTheme.button(tr("ui.reroll"))
	reroll.pressed.connect(_on_reroll)
	_col.add_child(reroll)
	_name = LineEdit.new()
	_name.placeholder_text = tr("ui.name")
	_name.accessibility_name = tr("ui.name")
	_name.custom_minimum_size = Vector2(0, 96)
	_name.max_length = 16
	_name.alignment = HORIZONTAL_ALIGNMENT_CENTER
	_col.add_child(_name)
	_col.add_child(InkTheme.label(tr("ui.origin"), 32, InkTheme.INK_SOFT))
	var origins: GridContainer = GridContainer.new()
	origins.columns = 2
	origins.add_theme_constant_override("h_separation", 12)
	origins.add_theme_constant_override("v_separation", 12)
	_col.add_child(origins)
	var origin_ids: Array[String] = [
		"orphan",
		"sect_disciple",
		"merchant_heir",
		"fallen_noble",
		"wanderer",
		"hermit",
	]
	for origin_id: String in origin_ids:
		var button: Button = InkTheme.button(tr("origin.%s" % origin_id))
		button.pressed.connect(_on_origin.bind(origin_id))
		_origin_buttons[origin_id] = button
		origins.add_child(button)
	_origin_blurb = InkTheme.label("", 32, InkTheme.INK_SOFT)
	_col.add_child(_origin_blurb)
	_error = InkTheme.label("", 32, InkTheme.CINNABAR)
	_col.add_child(_error)
	var begin: Button = InkTheme.button(tr("ui.begin"))
	begin.pressed.connect(_on_begin)
	_col.add_child(begin)
	_fade_in(0.0, 0.55)
	refresh()


func _fade_in(from_alpha: float, seconds: float) -> void:
	if Settings.reduced_motion:
		_panel.modulate.a = 1.0
		return
	_panel.modulate.a = from_alpha
	var tween: Tween = create_tween()
	tween.tween_property(_panel, "modulate:a", 1.0, seconds)


func refresh() -> void:
	if Game.sim == null:
		return
	var state: GameState = Game.sim.state
	_tier.text = tr("tier.%s" % state.root_tier) if state.root_tier != "" else ""
	var parts: PackedStringArray = PackedStringArray()
	var elements: Array[String] = ["wood", "fire", "earth", "metal", "water"]
	for i: int in elements.size():
		parts.append("%s %d" % [tr("element.%s" % elements[i]), state.root_weights[i]])
	_weights.text = "  ".join(parts)
	_rerolls.text = (
		"%s %s" % [tr("ui.rerolls_left"), NumberFormat.format(float(state.rerolls_left))]
	)
	if _chosen_origin != "":
		_origin_blurb.text = tr("origin.%s_blurb" % _chosen_origin)
	_refresh_origins(state)
	if state.last_life.is_empty():
		_last_life.text = ""
	else:
		_last_life.text = _last_life_text(state)


func _refresh_origins(state: GameState) -> void:
	for origin_id: String in _origin_buttons.keys():
		var button: Button = _origin_buttons[origin_id]
		var sealed: bool = (
			(origin_id == "wanderer" or origin_id == "hermit")
			and not state.unlocked_origins.has(origin_id)
		)
		button.disabled = sealed
		if sealed:
			button.text = "%s  %s" % [tr("origin.%s" % origin_id), tr("ui.origin_sealed")]
		else:
			button.text = tr("origin.%s" % origin_id)


func _last_life_text(state: GameState) -> String:
	var last: Dictionary = state.last_life
	var realm_key: String = Game.content.realm_name_key(str(last.get("realm_id", "")))
	return (
		"%s: %s\n%s  %s %s\n%s %s  %s %s  %s %s"
		% [
			tr("ui.last_life"),
			str(last.get("name", "")),
			tr(realm_key),
			tr("ui.age"),
			NumberFormat.format(float(last.get("age_years", 0.0))),
			tr("ui.dao_insight"),
			NumberFormat.format(float(last.get("insight_gain", 0.0))),
			tr("ui.bestiary"),
			NumberFormat.format(float(last.get("bestiary", 0))),
			tr("ui.achievements"),
			NumberFormat.format(float(last.get("achievements", 0))),
		]
	)


func _on_reroll() -> void:
	var result: SimResult = Game.send(SimCommand.new("reroll_root"))
	_error.text = "" if result.ok else tr(result.error_key)
	refresh()
	_fade_in(0.2, 0.4)


func _on_origin(origin_id: String) -> void:
	_chosen_origin = origin_id
	var result: SimResult = Game.send(SimCommand.new("choose_origin", {"origin_id": origin_id}))
	_error.text = "" if result.ok else tr(result.error_key)
	refresh()


func _on_begin() -> void:
	var named: SimResult = Game.send(SimCommand.new("set_name", {"name": _name.text}))
	if not named.ok:
		_error.text = tr(named.error_key)
		return
	var begun: SimResult = Game.send(SimCommand.new("begin_life"))
	if not begun.ok:
		_error.text = tr(begun.error_key)
		return
	_error.text = ""
	began.emit()
