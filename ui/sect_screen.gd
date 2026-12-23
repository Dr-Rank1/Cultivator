extends ScrollContainer

## Sect preview, rank, mission board, shop, master, and rival duel.

signal fight_requested(enemy_id: String)

var _body: VBoxContainer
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
	_body.add_child(InkTheme.label(tr("ui.sect"), 48, InkTheme.INK, true))
	var hall: String = "sect_azure"
	if state.sect_id == "jade_furnace":
		hall = "sect_jade"
	elif state.sect_id == "iron_mountain":
		hall = "sect_iron"
	_body.add_child(ShellChrome.banner(hall))
	if not SectFlow.unlocked(state, Game.content):
		_body.add_child(InkTheme.label(tr("ui.sect_locked"), 32, InkTheme.INK_SOFT))
		return
	if state.sect_id == "":
		_add_preview()
		return
	_add_member(state)


func _add_preview() -> void:
	_body.add_child(InkTheme.label(tr("ui.sect_preview"), 36, InkTheme.INK, true))
	for sect_id: String in Game.content.sects.keys():
		var sect: Dictionary = Game.content.sects[sect_id]
		_body.add_child(InkTheme.label(tr(str(sect.get("name_key", ""))), 36, InkTheme.INK, true))
		_body.add_child(InkTheme.label(tr(str(sect.get("master_key", ""))), 32, InkTheme.INK_SOFT))
		_body.add_child(InkTheme.label(tr(str(sect.get("blurb_key", ""))), 28, InkTheme.INK))
		_body.add_child(InkTheme.label(tr(str(sect.get("perk_key", ""))), 28, InkTheme.JADE))
		_body.add_child(InkTheme.label(tr(str(sect.get("cost_key", ""))), 28, InkTheme.CINNABAR))
		var join: Button = InkTheme.button(tr("ui.sect_join"))
		join.pressed.connect(_on_join.bind(sect_id))
		_body.add_child(join)


func _add_member(state: GameState) -> void:
	var sect: Dictionary = Game.content.sects.get(state.sect_id, {})
	_body.add_child(InkTheme.label(tr(str(sect.get("name_key", ""))), 40, InkTheme.INK, true))
	_body.add_child(
		InkTheme.label(
			"%s %s" % [tr("ui.sect_rank"), tr("sect.rank_%d" % state.sect_rank)], 32, InkTheme.INK
		)
	)
	_body.add_child(
		InkTheme.label(
			"%s %s" % [tr("ui.sect_contrib"), NumberFormat.format(state.contribution)],
			32,
			InkTheme.INK_SOFT
		)
	)
	_add_board(state)
	_add_master(state)
	_add_shop(state)
	var rival: Button = InkTheme.button(tr("ui.sect_rival"))
	rival.pressed.connect(_on_rival)
	_body.add_child(rival)
	var leave: Button = InkTheme.button(tr("ui.sect_leave"))
	leave.pressed.connect(_on_leave)
	_body.add_child(leave)
	var pad: Control = Control.new()
	pad.custom_minimum_size = Vector2(0, 48)
	_body.add_child(pad)


func _make_stamp(state: GameState) -> String:
	return (
		"%s|%s|%s|%s|%s|%s|%s"
		% [
			state.sect_id,
			str(state.sect_rank),
			NumberFormat.format(state.contribution),
			str(state.sect_board),
			state.sect_mission,
			NumberFormat.format(state.sect_mission_left_s),
			str(state.known_techniques.size()),
		]
	)


func _add_board(state: GameState) -> void:
	_body.add_child(InkTheme.label(tr("ui.sect_board"), 36, InkTheme.INK, true))
	if state.sect_mission != "":
		var active: Dictionary = Game.content.sect_missions.get(state.sect_mission, {})
		_body.add_child(
			InkTheme.label(tr(str(active.get("name_key", state.sect_mission))), 32, InkTheme.JADE)
		)
		if str(active.get("kind", "")) == "escort":
			_body.add_child(
				InkTheme.label(NumberFormat.format(state.sect_mission_left_s), 32, InkTheme.INK)
			)
			var claim: Button = InkTheme.button(tr("ui.mission_claim"))
			claim.pressed.connect(_on_claim)
			_body.add_child(claim)
	for mission_id: String in state.sect_board:
		var row: Dictionary = Game.content.sect_missions.get(mission_id, {})
		_body.add_child(InkTheme.label(tr(str(row.get("name_key", mission_id))), 32, InkTheme.INK))
		var start: Button = InkTheme.button(tr("ui.mission_start"))
		start.pressed.connect(_on_mission.bind(mission_id))
		_body.add_child(start)


func _add_master(state: GameState) -> void:
	_body.add_child(InkTheme.label(tr("ui.sect_master"), 36, InkTheme.INK, true))
	for tech_id: String in Game.content.techniques.keys():
		var tech: Dictionary = Game.content.techniques[tech_id]
		if str(tech.get("sect_id", "")) != state.sect_id:
			continue
		_body.add_child(InkTheme.label(tr(str(tech.get("name_key", tech_id))), 32, InkTheme.INK))
		if state.known_techniques.has(tech_id):
			continue
		var learn: Button = InkTheme.button(tr("ui.sect_learn"))
		learn.pressed.connect(_on_learn.bind(tech_id))
		_body.add_child(learn)


func _add_shop(state: GameState) -> void:
	_body.add_child(InkTheme.label(tr("ui.sect_shop"), 36, InkTheme.INK, true))
	for shop_id: String in Game.content.sect_shop.keys():
		var row: Dictionary = Game.content.sect_shop[shop_id]
		if str(row.get("sect_id", "")) != state.sect_id:
			continue
		_body.add_child(InkTheme.label(tr(str(row.get("name_key", shop_id))), 32, InkTheme.INK))
		var buy: Button = InkTheme.button(tr("ui.shop_buy"))
		buy.pressed.connect(_on_buy.bind(shop_id))
		_body.add_child(buy)


func _on_join(sect_id: String) -> void:
	Game.send(SimCommand.new("join_sect", {"sect_id": sect_id}))
	refresh()


func _on_leave() -> void:
	Game.send(SimCommand.new("leave_sect"))
	refresh()


func _on_mission(mission_id: String) -> void:
	var result: SimResult = Game.send(SimCommand.new("start_mission", {"mission_id": mission_id}))
	if result.ok and str(result.data.get("action", "")) == "fight":
		fight_requested.emit(str(result.data.get("enemy_id", "")))
	refresh()


func _on_claim() -> void:
	Game.send(SimCommand.new("claim_mission"))
	refresh()


func _on_learn(technique_id: String) -> void:
	Game.send(SimCommand.new("learn_technique", {"technique_id": technique_id}))
	refresh()


func _on_buy(shop_id: String) -> void:
	Game.send(SimCommand.new("buy_shop", {"shop_id": shop_id}))
	refresh()


func _on_rival() -> void:
	var result: SimResult = Game.send(SimCommand.new("start_rival"))
	if result.ok:
		fight_requested.emit(str(result.data.get("enemy_id", "")))
	refresh()
