extends PanelContainer

## Preparation: requirements, consumables, and the sim's success band.

signal closed
signal begun

var _title: Label
var _need: Label
var _band: Label
var _meta: Label
var _pill: Button
var _talisman: Button
var _artifact: Button
var _begin: Button
var _use_pill: bool = false
var _use_talisman: bool = false
var _use_artifact: bool = false


func _ready() -> void:
	visible = false
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var pad: MarginContainer = MarginContainer.new()
	pad.add_theme_constant_override("margin_left", 36)
	pad.add_theme_constant_override("margin_right", 36)
	pad.add_theme_constant_override("margin_top", 80)
	pad.add_theme_constant_override("margin_bottom", 48)
	add_child(pad)
	var box: VBoxContainer = VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	pad.add_child(box)
	_title = InkTheme.label(tr("ui.prep_title"), Settings.font_size(48), InkTheme.INK, true)
	box.add_child(_title)
	_need = InkTheme.label("", Settings.font_size(32), InkTheme.INK_SOFT)
	box.add_child(_need)
	_band = InkTheme.label("", Settings.font_size(36), InkTheme.CINNABAR)
	box.add_child(_band)
	_meta = InkTheme.label("", Settings.font_size(32), InkTheme.INK)
	box.add_child(_meta)
	_pill = InkTheme.button(tr("ui.prep_pill"))
	_pill.pressed.connect(_toggle_pill)
	box.add_child(_pill)
	_talisman = InkTheme.button(tr("ui.prep_talisman"))
	_talisman.pressed.connect(_toggle_talisman)
	box.add_child(_talisman)
	_artifact = InkTheme.button(tr("ui.prep_artifact"))
	_artifact.pressed.connect(_toggle_artifact)
	box.add_child(_artifact)
	_begin = InkTheme.button(tr("ui.prep_begin"))
	_begin.pressed.connect(_on_begin)
	box.add_child(_begin)
	var back: Button = InkTheme.button(tr("ui.back"))
	back.pressed.connect(_on_back)
	box.add_child(back)


func open() -> void:
	visible = true
	_use_pill = false
	_use_talisman = false
	_use_artifact = false
	refresh()


func refresh() -> void:
	if Game.sim == null:
		return
	var state: GameState = Game.sim.state
	var block: String = TribulationPrep.block_key(state, Game.content)
	_need.text = "" if block == "" else tr(block)
	_begin.disabled = block != ""
	var loadout: Dictionary = _loadout()
	var preview: Dictionary = TribulationPrep.preview(state, Game.content, loadout)
	_band.text = (
		"%s %s-%s"
		% [
			tr("ui.prep_estimate"),
			NumberFormat.format(float(preview.get("low", 0.0)) * 100.0),
			NumberFormat.format(float(preview.get("high", 0.0)) * 100.0),
		]
	)
	_meta.text = (
		"%s %s    %s %s    %s %s"
		% [
			tr("ui.dao_heart"),
			NumberFormat.format(state.dao_heart),
			tr("ui.karma"),
			NumberFormat.format(state.karma),
			tr("ui.prep_insight"),
			NumberFormat.format(float(state.tribulation_insight)),
		]
	)
	_pill.disabled = not TribulationPrep.can_use_pill(state)
	_talisman.disabled = state.talismans <= 0
	_artifact.disabled = state.artifact_charges <= 0
	_style_disabled(_pill)
	_style_disabled(_talisman)
	_style_disabled(_artifact)
	_pill.text = "%s  %s" % [tr("ui.prep_pill"), tr("ui.on") if _use_pill else tr("ui.off")]
	_talisman.text = (
		"%s  %s" % [tr("ui.prep_talisman"), tr("ui.on") if _use_talisman else tr("ui.off")]
	)
	_artifact.text = (
		"%s  %s" % [tr("ui.prep_artifact"), tr("ui.on") if _use_artifact else tr("ui.off")]
	)


func _style_disabled(button: Button) -> void:
	button.add_theme_color_override("font_disabled_color", InkTheme.INK)
	var box: StyleBoxFlat = StyleBoxFlat.new()
	box.bg_color = InkTheme.PAPER_SHADOW
	box.set_corner_radius_all(18)
	box.content_margin_left = 16
	box.content_margin_right = 16
	box.content_margin_top = 12
	box.content_margin_bottom = 12
	button.add_theme_stylebox_override("disabled", box)


func _loadout() -> Dictionary:
	return {
		"use_pill": _use_pill,
		"use_talisman": _use_talisman,
		"use_artifact": _use_artifact,
	}


func _toggle_pill() -> void:
	_use_pill = not _use_pill
	refresh()


func _toggle_talisman() -> void:
	_use_talisman = not _use_talisman
	refresh()


func _toggle_artifact() -> void:
	_use_artifact = not _use_artifact
	refresh()


func _on_begin() -> void:
	var result: SimResult = Game.start_tribulation(_loadout())
	if not result.ok:
		_need.text = tr(result.error_key)
		return
	visible = false
	begun.emit()


func _on_back() -> void:
	visible = false
	closed.emit()
