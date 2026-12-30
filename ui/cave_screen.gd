extends ScrollContainer

## Vertical cave cutaway with tappable buildings and garden plots.

var _body: VBoxContainer
var _status: Label
var _stamp: String = ""


func _ready() -> void:
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	clip_contents = true
	horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_body = VBoxContainer.new()
	_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_body.add_theme_constant_override("separation", 10)
	add_child(_body)
	refresh()


func refresh() -> void:
	if _body == null or Game.sim == null:
		return
	var stamp: String = _make_stamp(Game.sim.state)
	if stamp == _stamp and _body.get_child_count() > 0:
		return
	_stamp = stamp
	for child: Node in _body.get_children():
		child.queue_free()
	var state: GameState = Game.sim.state
	_body.add_child(InkTheme.label(tr("ui.cave"), 48, InkTheme.INK, true))
	_body.add_child(ShellChrome.banner("cave"))
	if not CaveFlow.unlocked(state, Game.content):
		_body.add_child(InkTheme.label(tr("ui.cave_locked"), 32, InkTheme.INK_SOFT))
		return
	_status = InkTheme.label(_queue_text(state), 32, InkTheme.INK)
	_body.add_child(_status)
	_body.add_child(
		InkTheme.label(
			"%s %s" % [tr("item.stones"), NumberFormat.format(state.stones)], 32, InkTheme.INK_SOFT
		)
	)
	for building_id: String in Game.content.cave_buildings.keys():
		_body.add_child(_building_card(state, building_id))
	_add_garden(state)
	var pad: Control = Control.new()
	pad.custom_minimum_size = Vector2(0, 24)
	_body.add_child(pad)


func _make_stamp(state: GameState) -> String:
	var timers: String = ""
	for job: Dictionary in state.cave_queue:
		timers += "%s%d|" % [str(job.get("id", "")), ceili(float(job.get("left_s", 0.0)))]
	for plot: Dictionary in state.garden_plots:
		timers += "%s%d|" % [str(plot.get("herb", "")), ceili(float(plot.get("left_s", 0.0)))]
	return (
		"%s|%s|%s"
		% [
			str(state.cave_ranks),
			timers,
			NumberFormat.format(state.stones),
		]
	)


func _building_card(state: GameState, building_id: String) -> PanelContainer:
	var building: Dictionary = Game.content.cave_buildings.get(building_id, {})
	var card: PanelContainer = PanelContainer.new()
	var box: VBoxContainer = VBoxContainer.new()
	box.add_theme_constant_override("separation", 6)
	card.add_child(box)
	var rank: int = CaveFlow.rank_of(state, building_id)
	box.add_child(
		InkTheme.label(
			(
				"%s  %s %s"
				% [tr(str(building.get("name_key", building_id))), tr("ui.cave_rank"), str(rank)]
			),
			36,
			InkTheme.INK,
			true
		)
	)
	box.add_child(InkTheme.label(tr(str(building.get("blurb_key", ""))), 28, InkTheme.INK_SOFT))
	var button: Button = InkTheme.button(tr("ui.cave_upgrade" if rank > 0 else "ui.cave_build"))
	button.pressed.connect(_on_build.bind(building_id))
	box.add_child(button)
	return card


func _add_garden(state: GameState) -> void:
	if CaveFlow.rank_of(state, "herb_garden") < 1:
		return
	_body.add_child(InkTheme.label(tr("building.herb_garden"), 36, InkTheme.JADE, true))
	for i: int in state.garden_plots.size():
		var plot: Dictionary = state.garden_plots[i]
		var herb: String = str(plot.get("herb", ""))
		var left: float = float(plot.get("left_s", 0.0))
		var line: String = "%s %s" % [tr("ui.cave_plot"), str(i + 1)]
		if herb == "":
			line += "  %s" % tr("ui.cave_idle")
		elif left > 0.0:
			line += "  %s" % LocaleText.countdown(left)
		else:
			line += "  %s" % tr("ui.cave_ready")
		_body.add_child(InkTheme.label(line, 32, InkTheme.INK))
		if herb == "":
			var plant: Button = InkTheme.button(tr("ui.cave_plant"))
			plant.pressed.connect(_on_plant.bind(i))
			_body.add_child(plant)
		elif left <= 0.0:
			var harvest: Button = InkTheme.button(tr("ui.cave_harvest"))
			harvest.pressed.connect(_on_harvest.bind(i))
			_body.add_child(harvest)


func _queue_text(state: GameState) -> String:
	if state.cave_queue.is_empty():
		return "%s: %s" % [tr("ui.cave_queue"), tr("ui.cave_idle")]
	var job: Dictionary = state.cave_queue[0]
	var building: Dictionary = Game.content.cave_buildings.get(str(job.get("id", "")), {})
	return (
		"%s: %s %s"
		% [
			tr("ui.cave_building"),
			tr(str(building.get("name_key", ""))),
			LocaleText.countdown(float(job.get("left_s", 0.0))),
		]
	)


func _on_build(building_id: String) -> void:
	Game.send(SimCommand.new("start_build", {"building_id": building_id}))
	refresh()


func _on_plant(index: int) -> void:
	Game.send(SimCommand.new("plant_plot", {"index": index}))
	refresh()


func _on_harvest(index: int) -> void:
	Game.send(SimCommand.new("harvest_plot", {"index": index}))
	refresh()
