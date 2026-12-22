extends VBoxContainer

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


func _ready() -> void:
	add_theme_constant_override("separation", 16)
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	var title: Label = InkTheme.label(tr("ui.new_life"), 52, InkTheme.INK, true)
	add_child(title)
	_panel = PanelContainer.new()
	_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_child(_panel)
	var root_box: VBoxContainer = VBoxContainer.new()
	root_box.add_theme_constant_override("separation", 8)
	_panel.add_child(root_box)
	root_box.add_child(InkTheme.label(tr("ui.root_reveal"), 32, InkTheme.INK_SOFT))
	_tier = InkTheme.label("", 44, InkTheme.INK, true)
	root_box.add_child(_tier)
	_weights = InkTheme.label("", 32, InkTheme.INK)
	root_box.add_child(_weights)
	_rerolls = InkTheme.label("", 32, InkTheme.INK_SOFT)
	add_child(_rerolls)
	var reroll: Button = InkTheme.button(tr("ui.reroll"))
	reroll.pressed.connect(_on_reroll)
	add_child(reroll)
	_name = LineEdit.new()
	_name.placeholder_text = tr("ui.name")
	_name.custom_minimum_size = Vector2(0, 96)
	_name.max_length = 16
	_name.alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(_name)
	add_child(InkTheme.label(tr("ui.origin"), 32, InkTheme.INK_SOFT))
	var origins: GridContainer = GridContainer.new()
	origins.columns = 2
	origins.add_theme_constant_override("h_separation", 12)
	origins.add_theme_constant_override("v_separation", 12)
	add_child(origins)
	for origin_id: String in ["orphan", "sect_disciple", "merchant_heir", "fallen_noble"]:
		var button: Button = InkTheme.button(tr("origin.%s" % origin_id))
		button.pressed.connect(_on_origin.bind(origin_id))
		origins.add_child(button)
	_origin_blurb = InkTheme.label("", 32, InkTheme.INK_SOFT)
	add_child(_origin_blurb)
	_error = InkTheme.label("", 32, InkTheme.CINNABAR)
	add_child(_error)
	var begin: Button = InkTheme.button(tr("ui.begin"))
	begin.pressed.connect(_on_begin)
	add_child(begin)
	_panel.modulate.a = 0.0
	var tween: Tween = create_tween()
	tween.tween_property(_panel, "modulate:a", 1.0, 0.55)
	refresh()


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


func _on_reroll() -> void:
	var result: SimResult = Game.send(SimCommand.new("reroll_root"))
	_error.text = "" if result.ok else tr(result.error_key)
	refresh()
	_panel.modulate.a = 0.2
	var tween: Tween = create_tween()
	tween.tween_property(_panel, "modulate:a", 1.0, 0.4)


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
