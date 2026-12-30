extends ScrollContainer

## Dao Tree constellation, mandates, achievements, bestiary, and codex.

var _body: VBoxContainer
var _stamp: String = ""
var _picked: String = ""
var _status_key: String = ""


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
	Game.send(SimCommand.new("mandate_refresh", {"tz": _tz_seconds()}))
	var stamp: String = _make_stamp(Game.sim.state)
	if stamp == _stamp and _body.get_child_count() > 0:
		return
	_stamp = stamp
	for child: Node in _body.get_children():
		child.queue_free()
	var state: GameState = Game.sim.state
	_body.add_child(InkTheme.label(tr("ui.dao_tree"), 48, InkTheme.INK, true))
	_body.add_child(
		InkTheme.label(
			"%s %s" % [tr("ui.dao_insight"), NumberFormat.format(state.dao_insight)],
			32,
			InkTheme.INK_SOFT
		)
	)
	_add_last_life(state)
	if _status_key != "":
		_body.add_child(InkTheme.label(tr(_status_key), 32, InkTheme.CINNABAR))
	elif _picked != "":
		_body.add_child(InkTheme.label(tr("dao.%s" % _picked), 32, InkTheme.INK_SOFT))
	_add_tree(state)
	_add_mandates(state)
	_add_list(tr("ui.achievements"), Game.content.achievements, state.achievements)
	_add_bestiary(state)
	_add_codex(state)
	if Reincarnation.unlocked(state, Game.content):
		var rebirth: Button = InkTheme.button(tr("ui.reincarnate"))
		rebirth.pressed.connect(_on_reincarnate)
		_body.add_child(rebirth)
	var pad: Control = Control.new()
	pad.custom_minimum_size = Vector2(0, 24)
	_body.add_child(pad)


func _add_last_life(state: GameState) -> void:
	if state.last_life.is_empty():
		return
	_body.add_child(InkTheme.label(tr("ui.last_life"), 36, InkTheme.INK, true))
	(
		_body
		. add_child(
			(
				InkTheme
				. label(
					(
						"%s  %s  %s"
						% [
							str(state.last_life.get("name", "")),
							tr(
								Game.content.realm_name_key(
									str(state.last_life.get("realm_id", ""))
								)
							),
							NumberFormat.format(float(state.last_life.get("insight_gain", 0.0))),
						]
					),
					32,
					InkTheme.INK_SOFT
				)
			)
		)
	)


func _add_tree(state: GameState) -> void:
	var grid: GridContainer = GridContainer.new()
	grid.columns = 2
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 12)
	_body.add_child(grid)
	var ids: Array[String] = []
	for node_id: String in Game.content.dao_nodes.keys():
		ids.append(node_id)
	ids.sort()
	for node_id: String in ids:
		var owned: bool = state.dao_nodes.has(node_id)
		var button: Button = InkTheme.button(tr("dao.%s" % node_id))
		button.custom_minimum_size = Vector2(0, 96)
		button.modulate = InkTheme.JADE if owned else Color.WHITE
		button.pressed.connect(_on_pick.bind(node_id))
		grid.add_child(button)
	var buy: Button = InkTheme.button(tr("ui.dao_buy"))
	buy.pressed.connect(_on_buy)
	_body.add_child(buy)
	var respec: Button = InkTheme.button(tr("ui.dao_respec"))
	respec.pressed.connect(_on_respec)
	_body.add_child(respec)


func _add_mandates(state: GameState) -> void:
	_body.add_child(InkTheme.label(tr("ui.mandates"), 36, InkTheme.INK, true))
	var today: String = LocaleText.date(str(state.mandates.get("day", "")))
	if today != "":
		_body.add_child(InkTheme.label(today, 32, InkTheme.INK_SOFT))
	var ids: Variant = state.mandates.get("ids", [])
	if typeof(ids) != TYPE_ARRAY:
		return
	for mandate_raw: Variant in ids:
		var mandate_id: String = str(mandate_raw)
		var row: Dictionary = Game.content.mandates.get(mandate_id, {})
		var line: String = tr(str(row.get("name_key", mandate_id)))
		var claim: Button = InkTheme.button("%s  %s" % [line, tr("ui.mandate_claim")])
		claim.pressed.connect(_on_claim.bind(mandate_id))
		_body.add_child(claim)


func _add_list(title: String, rows: Dictionary, owned: Dictionary) -> void:
	_body.add_child(InkTheme.label(title, 36, InkTheme.INK, true))
	for row_id: String in rows.keys():
		var row: Dictionary = rows[row_id]
		var mark: String = "●" if bool(owned.get(row_id, false)) else "○"
		_body.add_child(
			InkTheme.label(
				"%s %s" % [mark, tr(str(row.get("name_key", row_id)))], 32, InkTheme.INK_SOFT
			)
		)


func _add_bestiary(state: GameState) -> void:
	_body.add_child(InkTheme.label(tr("ui.bestiary"), 36, InkTheme.INK, true))
	for enemy_id: String in Game.content.enemies.keys():
		if not bool(state.bestiary.get(enemy_id, false)):
			continue
		var enemy: Dictionary = Game.content.enemies[enemy_id]
		_body.add_child(
			InkTheme.label(tr(str(enemy.get("name_key", enemy_id))), 32, InkTheme.INK_SOFT)
		)
		var blurb_key: String = "enemy.%s_blurb" % enemy_id
		if TranslationServer.translate(blurb_key) != blurb_key:
			_body.add_child(InkTheme.label(tr(blurb_key), 32, InkTheme.INK_SOFT))


func _add_codex(state: GameState) -> void:
	_body.add_child(InkTheme.label(tr("ui.codex"), 36, InkTheme.INK, true))
	for event_id: String in state.codex.keys():
		var title_key: String = "event.%s" % event_id
		var title: String = tr(title_key)
		if title == title_key:
			title = event_id
		_body.add_child(InkTheme.label(title, 32, InkTheme.INK_SOFT))


func _on_pick(node_id: String) -> void:
	_picked = node_id
	_buy_picked()


func _on_buy() -> void:
	_buy_picked()


func _buy_picked() -> void:
	if _picked == "":
		_status_key = "error.dao_pick"
		_stamp = ""
		refresh()
		return
	var result: SimResult = Game.send(SimCommand.new("dao_buy", {"node_id": _picked}))
	_status_key = "" if result.ok else result.error_key
	_stamp = ""
	refresh()


func _on_respec() -> void:
	Game.send(SimCommand.new("dao_respec"))
	_stamp = ""
	refresh()


func _on_claim(mandate_id: String) -> void:
	Game.send(SimCommand.new("mandate_claim", {"mandate_id": mandate_id}))
	_stamp = ""
	refresh()


func _on_reincarnate() -> void:
	Game.send(SimCommand.new("reincarnate"))
	_stamp = ""


func _make_stamp(state: GameState) -> String:
	return (
		"%s|%s|%s|%s|%s|%s"
		% [
			str(state.dao_insight),
			str(state.dao_nodes.size()),
			str(state.achievements.size()),
			str(state.mandates.get("day", "")),
			_picked,
			_status_key,
		]
	)


func _tz_seconds() -> int:
	var zone: Dictionary = Time.get_time_zone_from_system()
	return int(zone.get("bias", 0)) * 60
