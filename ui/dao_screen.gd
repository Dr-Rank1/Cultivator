extends ScrollContainer

## Dao Tree constellation, mandates, achievements, bestiary, and codex.

var _body: VBoxContainer
var _sky: DaoConstellation
var _insight: Label
var _detail: VBoxContainer
var _lists: VBoxContainer
var _stamp: String = ""
var _picked: String = ""
var _status_key: String = ""


func _ready() -> void:
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	clip_contents = true
	horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_body = _column(self)
	_body.add_child(InkTheme.label(tr("ui.dao_tree"), 48, InkTheme.INK, true))
	_insight = InkTheme.label("", 32, InkTheme.INK)
	_body.add_child(_insight)
	_sky = DaoConstellation.new()
	_sky.picked.connect(_on_pick)
	_body.add_child(_sky)
	_body.add_child(InkTheme.label(tr("ui.dao_legend"), 32, InkTheme.INK_SOFT))
	_detail = _column(_body)
	_lists = _column(_body)
	refresh()


func refresh() -> void:
	if _body == null or Game.sim == null:
		return
	Game.send(SimCommand.new("mandate_refresh", {"tz": _tz_seconds()}))
	var state: GameState = Game.sim.state
	var stamp: String = _make_stamp(state)
	if stamp == _stamp:
		return
	_stamp = stamp
	_insight.text = "%s %s" % [tr("ui.dao_insight"), NumberFormat.format(state.dao_insight)]
	_sky.show_pick(_picked)
	_clear(_detail)
	_clear(_lists)
	_add_detail(state)
	_add_last_life(state)
	_add_mandates(state)
	if Reincarnation.unlocked(state, Game.content):
		_add_button(_lists, tr("ui.reincarnate"), _on_reincarnate)
	if not state.dao_nodes.is_empty():
		_add_button(_lists, tr("ui.dao_respec"), _on_respec)
	_add_heavens()
	_add_list(tr("ui.achievements"), Game.content.achievements, state.achievements)
	_add_bestiary(state)
	_add_codex(state)
	var pad: Control = Control.new()
	pad.custom_minimum_size = Vector2(0, 24)
	_lists.add_child(pad)


func _column(parent: Control) -> VBoxContainer:
	var box: VBoxContainer = VBoxContainer.new()
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.add_theme_constant_override("separation", 10)
	parent.add_child(box)
	return box


func _clear(box: Control) -> void:
	for child: Node in box.get_children():
		box.remove_child(child)
		child.queue_free()


func _add_button(box: Control, text: String, handler: Callable) -> Button:
	var button: Button = InkTheme.button(text)
	button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	button.pressed.connect(handler)
	box.add_child(button)
	return button


func _add_detail(state: GameState) -> void:
	if _status_key != "":
		_detail.add_child(InkTheme.label(tr(_status_key), 32, InkTheme.CINNABAR))
	if _picked == "":
		_detail.add_child(InkTheme.label(tr("ui.dao_pick_hint"), 32, InkTheme.INK_SOFT))
		return
	var db: ContentDB = Game.content
	var row: Dictionary = db.dao_nodes.get(_picked, {})
	_detail.add_child(InkTheme.label(tr("dao.%s" % _picked), 44, InkTheme.INK, true))
	for effect: Dictionary in DaoInfo.effects(db, _picked):
		var arg: String = LocaleText.active().number(float(effect["value"]))
		if effect.has("arg_key"):
			arg = tr(str(effect["arg_key"]))
		_detail.add_child(InkTheme.label(tr(str(effect["key"])) % arg, 32, InkTheme.INK))
	var block: String = DaoTree.can_buy(state, db, _picked)
	if block == "error.dao_owned":
		_detail.add_child(InkTheme.label(tr("ui.dao_owned"), 32, InkTheme.JADE))
		return
	var cost: String = tr("ui.dao_cost") % NumberFormat.format(float(row.get("cost", 0)))
	_detail.add_child(InkTheme.label(cost, 32, InkTheme.INK_SOFT))
	if block == "error.dao_prereq":
		for need: String in DaoInfo.needs(db, _picked):
			var line: String = tr("ui.dao_needs") % tr("dao.%s" % need)
			_detail.add_child(InkTheme.label(line, 32, InkTheme.CINNABAR))
	elif block != "":
		_detail.add_child(InkTheme.label(tr(block), 32, InkTheme.CINNABAR))
	_add_button(_detail, tr("ui.dao_buy"), _on_buy).disabled = block != ""


func _add_last_life(state: GameState) -> void:
	if state.last_life.is_empty():
		return
	_lists.add_child(InkTheme.label(tr("ui.last_life"), 36, InkTheme.INK, true))
	var realm_key: String = Game.content.realm_name_key(str(state.last_life.get("realm_id", "")))
	var gain: String = NumberFormat.format(float(state.last_life.get("insight_gain", 0.0)))
	var line: String = "%s  %s  %s" % [str(state.last_life.get("name", "")), tr(realm_key), gain]
	_lists.add_child(InkTheme.label(line, 32, InkTheme.INK_SOFT))


func _add_mandates(state: GameState) -> void:
	_lists.add_child(InkTheme.label(tr("ui.mandates"), 36, InkTheme.INK, true))
	var today: String = LocaleText.date(str(state.mandates.get("day", "")))
	if today != "":
		_lists.add_child(InkTheme.label(today, 32, InkTheme.INK_SOFT))
	var ids: Variant = state.mandates.get("ids", [])
	if typeof(ids) != TYPE_ARRAY:
		return
	for mandate_raw: Variant in ids:
		var mandate_id: String = str(mandate_raw)
		var row: Dictionary = Game.content.mandates.get(mandate_id, {})
		var line: String = tr(str(row.get("name_key", mandate_id)))
		var info: Dictionary = Mandates.progress(state, Game.content, mandate_id)
		var tail: String = tr("ui.mandate_claim")
		if bool(info["claimed"]):
			tail = tr("ui.mandate_done")
		elif not bool(info["ready"]):
			tail = (
				tr("ui.mandate_progress")
				% [NumberFormat.format(info["done"]), NumberFormat.format(info["need"])]
			)
		var claim: Button = _add_button(
			_lists, "%s  ·  %s" % [line, tail], _on_claim.bind(mandate_id)
		)
		claim.disabled = not bool(info["ready"])


func _add_heavens() -> void:
	_lists.add_child(InkTheme.label(tr("ui.heavens"), 36, InkTheme.INK, true))
	_lists.add_child(InkTheme.label(tr("ui.heavens_hint"), 32, InkTheme.INK_SOFT))
	for row: Dictionary in Game.content.drops.get("heavens", []):
		var line: String = "○ %s" % tr(str(row.get("name_key", "")))
		_lists.add_child(InkTheme.label(line, 32, InkTheme.INK_SOFT))


func _add_list(title: String, rows: Dictionary, owned: Dictionary) -> void:
	_lists.add_child(InkTheme.label(title, 36, InkTheme.INK, true))
	for row_id: String in rows.keys():
		var row: Dictionary = rows[row_id]
		var mark: String = "●" if bool(owned.get(row_id, false)) else "○"
		_lists.add_child(
			InkTheme.label(
				"%s %s" % [mark, tr(str(row.get("name_key", row_id)))], 32, InkTheme.INK_SOFT
			)
		)


func _add_bestiary(state: GameState) -> void:
	_lists.add_child(InkTheme.label(tr("ui.bestiary"), 36, InkTheme.INK, true))
	for enemy_id: String in Game.content.enemies.keys():
		if not bool(state.bestiary.get(enemy_id, false)):
			continue
		var enemy: Dictionary = Game.content.enemies[enemy_id]
		_lists.add_child(
			InkTheme.label(tr(str(enemy.get("name_key", enemy_id))), 36, InkTheme.INK, true)
		)
		var blurb_key: String = "enemy.%s_blurb" % enemy_id
		if TranslationServer.translate(blurb_key) != blurb_key:
			_lists.add_child(InkTheme.label(tr(blurb_key), 32, InkTheme.INK_SOFT))


func _add_codex(state: GameState) -> void:
	_lists.add_child(InkTheme.label(tr("ui.codex"), 36, InkTheme.INK, true))
	for event_id: String in state.codex.keys():
		var title_key: String = "event.%s" % event_id
		var title: String = tr(title_key)
		if title == title_key:
			title = event_id
		_lists.add_child(InkTheme.label(title, 32, InkTheme.INK_SOFT))


func _on_pick(node_id: String) -> void:
	_picked = node_id
	_status_key = ""
	Audio.play_ui("click")
	refresh()


func _on_buy() -> void:
	var result: SimResult = Game.send(SimCommand.new("dao_buy", {"node_id": _picked}))
	_status_key = "" if result.ok else result.error_key
	refresh()


func _on_respec() -> void:
	Game.send(SimCommand.new("dao_respec"))
	_status_key = ""
	refresh()


func _on_claim(mandate_id: String) -> void:
	var result: SimResult = Game.send(SimCommand.new("mandate_claim", {"mandate_id": mandate_id}))
	_status_key = "" if result.ok else result.error_key
	refresh()


func _on_reincarnate() -> void:
	Game.send(SimCommand.new("reincarnate"))
	_stamp = ""


func _make_stamp(state: GameState) -> String:
	return (
		"%s|%s|%s|%s|%s|%s|%s|%s"
		% [
			str(state.dao_insight),
			str(state.dao_nodes.size()),
			str(state.achievements.size()),
			str(state.mandates),
			str(state.bestiary.size() + state.codex.size()),
			state.realm_id,
			_picked,
			_status_key,
		]
	)


func _tz_seconds() -> int:
	var zone: Dictionary = Time.get_time_zone_from_system()
	return int(zone.get("bias", 0)) * 60
