extends PanelContainer

## Debug duel overlay. Hidden unless the build is a debug build.

var _body: Label
var _taps: int = 0
var _tap_msec: int = 0


func _ready() -> void:
	visible = false
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	offset_top = 120
	offset_bottom = 280
	_body = InkTheme.label("", 28, InkTheme.INK)
	add_child(_body)


func on_name_tap(event: InputEvent) -> void:
	var pressed: bool = false
	if DisplayServer.is_touchscreen_available():
		pressed = event is InputEventScreenTouch and (event as InputEventScreenTouch).pressed
	elif event is InputEventMouseButton:
		pressed = (event as InputEventMouseButton).pressed
	if pressed:
		note_tap()


func note_tap() -> void:
	if not OS.is_debug_build():
		return
	var now: int = Time.get_ticks_msec()
	if now - _tap_msec > 2000:
		_taps = 0
	_tap_msec = now
	_taps += 1
	if _taps >= 5:
		visible = not visible
		_taps = 0


func _process(_delta: float) -> void:
	refresh()


func refresh() -> void:
	if not visible or Game.combat == null:
		return
	var state: CombatState = Game.combat.state
	_body.text = (
		"%s %s\n%s %s\n%s %s\n%s %s\n%s %s\n%s %s"
		% [
			tr("ui.tick"),
			NumberFormat.format(float(state.tick)),
			tr("ui.seed"),
			NumberFormat.format(float(Game.combat_seed)),
			tr("ui.resonance"),
			NumberFormat.format(float(state.player.resonance)),
			tr("ui.telegraph"),
			NumberFormat.format(float(state.telegraph_left)),
			tr("ui.parry_tick"),
			NumberFormat.format(float(state.player.parry_tick)),
			tr("ui.fps"),
			NumberFormat.format(Engine.get_frames_per_second()),
		]
	)
