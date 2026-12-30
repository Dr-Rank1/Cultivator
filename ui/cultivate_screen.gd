extends ScrollContainer

## Cultivate screen. Reads sim state and sends commands.

signal training_requested
signal settings_requested
signal tribulation_requested
signal bag_requested
signal alchemy_requested
signal artifacts_requested

var _realm: Label
var _meta: Label
var _qi: Label
var _rate: Label
var _bar: ProgressBar
var _ring: Control
var _breath_result: Label
var _break_reason: Label
var _break_button: Button
var _seclusion_reason: Label
var _seclusion_button: Button
var _orb: Panel


func _ready() -> void:
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var column: VBoxContainer = VBoxContainer.new()
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.add_theme_constant_override("separation", 14)
	add_child(column)
	_realm = InkTheme.label("", 48, InkTheme.INK, true)
	column.add_child(_realm)
	_meta = InkTheme.label("", 32, InkTheme.INK_SOFT)
	column.add_child(_meta)
	_orb = Panel.new()
	_orb.custom_minimum_size = Vector2(220, 220)
	_orb.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var orb_box: StyleBoxFlat = StyleBoxFlat.new()
	orb_box.bg_color = Color(InkTheme.JADE.r, InkTheme.JADE.g, InkTheme.JADE.b, 0.35)
	orb_box.border_color = InkTheme.INK
	orb_box.set_border_width_all(2)
	orb_box.set_corner_radius_all(110)
	_orb.add_theme_stylebox_override("panel", orb_box)
	column.add_child(_orb)
	_qi = InkTheme.label("", 40, InkTheme.JADE)
	column.add_child(_qi)
	_rate = InkTheme.label("", 32, InkTheme.INK_SOFT)
	column.add_child(_rate)
	_bar = ProgressBar.new()
	_bar.custom_minimum_size = Vector2(0, 36)
	_bar.show_percentage = false
	_bar.max_value = 1.0
	column.add_child(_bar)
	_ring = Control.new()
	_ring.set_script(load("res://ui/breath_ring.gd"))
	_ring.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	column.add_child(_ring)
	var breath: Button = InkTheme.button(tr("ui.breath"))
	breath.pressed.connect(_on_breath)
	column.add_child(breath)
	_breath_result = InkTheme.label("", 36, InkTheme.INK)
	column.add_child(_breath_result)
	_break_button = InkTheme.button(tr("ui.breakthrough"))
	_break_button.pressed.connect(_on_breakthrough)
	column.add_child(_break_button)
	_break_reason = InkTheme.label("", 32, InkTheme.INK_SOFT)
	column.add_child(_break_reason)
	_seclusion_button = InkTheme.button(tr("ui.seclusion_start"))
	_seclusion_button.pressed.connect(_on_seclusion)
	column.add_child(_seclusion_button)
	_seclusion_reason = InkTheme.label("", 32, InkTheme.INK_SOFT)
	column.add_child(_seclusion_reason)
	var training: Button = InkTheme.button(tr("ui.training"))
	training.pressed.connect(func() -> void: training_requested.emit())
	column.add_child(training)
	var bag: Button = InkTheme.button(tr("ui.bag"))
	bag.pressed.connect(func() -> void: bag_requested.emit())
	column.add_child(bag)
	var alchemy: Button = InkTheme.button(tr("ui.alchemy"))
	alchemy.pressed.connect(func() -> void: alchemy_requested.emit())
	column.add_child(alchemy)
	var artifacts: Button = InkTheme.button(tr("ui.artifacts"))
	artifacts.pressed.connect(func() -> void: artifacts_requested.emit())
	column.add_child(artifacts)
	var settings: Button = InkTheme.button(tr("ui.settings"))
	settings.pressed.connect(func() -> void: settings_requested.emit())
	column.add_child(settings)
	if OS.is_debug_build():
		var rain: Button = InkTheme.button(tr("ui.debug_rain"))
		rain.pressed.connect(_on_debug_rain)
		column.add_child(rain)
		var foundation: Button = InkTheme.button(tr("ui.debug_foundation"))
		foundation.pressed.connect(_on_debug_foundation)
		column.add_child(foundation)
		var alchemy_debug: Button = InkTheme.button(tr("ui.debug_alchemy"))
		alchemy_debug.pressed.connect(_on_debug_alchemy)
		column.add_child(alchemy_debug)
		var core_debug: Button = InkTheme.button(tr("ui.debug_core"))
		core_debug.pressed.connect(_on_debug_core)
		column.add_child(core_debug)
	refresh()


func refresh() -> void:
	if Game.sim == null or not Game.sim.state.life_started:
		return
	var state: GameState = Game.sim.state
	var content: ContentDB = Game.content
	_realm.text = (
		"%s  %s %s"
		% [
			tr(content.realm_name_key(state.realm_id)),
			tr("ui.stage"),
			NumberFormat.format(float(state.stage_index + 1)),
		]
	)
	_meta.text = (
		"%s %s / %s    %s %s"
		% [
			tr("ui.age"),
			NumberFormat.format(state.age_years),
			NumberFormat.format(state.lifespan_years),
			state.cultivator_name,
			tr("tier.%s" % state.root_tier),
		]
	)
	_qi.text = "%s %s" % [tr("ui.qi"), NumberFormat.format(state.qi)]
	_rate.text = "%s %s" % [tr("ui.qi_per_second"), NumberFormat.format(Game.sim.qi_per_second())]
	var cost: float = Game.sim.stage_cost()
	_bar.value = 1.0 if cost <= 0.0 else clampf(state.qi / cost, 0.0, 1.0)
	if _ring.has_method("set_phase"):
		_ring.call("set_phase", state.breath_phase)
	if state.injured:
		_rate.text = "%s  %s" % [_rate.text, tr("ui.injured")]
	var block: String = Game.sim.breakthrough_block_key()
	_break_button.disabled = block != ""
	_break_reason.text = "" if block == "" else tr(block)
	var sealed: String = Game.sim.seclusion_block_key()
	_seclusion_button.disabled = sealed != ""
	_seclusion_reason.text = (
		tr("ui.seclusion_locked")
		if sealed == "ui.seclusion_locked"
		else (tr(sealed) if sealed != "" else tr("ui.seclusion"))
	)
	var pulse: float = (
		1.0 if Settings.reduced_motion else 1.0 + 0.04 * sin(state.breath_phase * TAU)
	)
	_orb.scale = Vector2(pulse, pulse)


func _on_breath() -> void:
	var result: SimResult = Game.send(SimCommand.new("breath_tap"))
	if not result.ok:
		_breath_result.text = tr(result.error_key)
		return
	var grade: String = str(result.data.get("grade", "miss"))
	_breath_result.text = (
		"%s  %s %s"
		% [
			tr("ui.%s" % grade),
			tr("ui.combo"),
			NumberFormat.format(float(result.data.get("combo", 0))),
		]
	)
	if grade == "perfect":
		Haptics.perfect()
	refresh()


func _on_breakthrough() -> void:
	if Game.sim.at_major_gate() and Game.sim.breakthrough_block_key() == "":
		tribulation_requested.emit()
		return
	var result: SimResult = Game.send(SimCommand.new("breakthrough"))
	if not result.ok:
		_break_reason.text = tr(result.error_key)
	refresh()


func _on_debug_rain() -> void:
	Game.debug_jump_rain()
	refresh()


func _on_debug_foundation() -> void:
	Game.debug_jump_foundation()
	refresh()


func _on_debug_alchemy() -> void:
	Game.send(SimCommand.new("unlock_alchemy"))
	refresh()


func _on_debug_core() -> void:
	Game.debug_jump_core()
	refresh()


func _on_seclusion() -> void:
	var result: SimResult = Game.send(SimCommand.new("start_seclusion", {"seconds": 3600.0}))
	if not result.ok:
		_seclusion_reason.text = tr(result.error_key)
	refresh()
