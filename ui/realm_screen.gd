extends PanelContainer

## Secret Realm map, relic choice, HUD, and run summary.

signal closed
signal fight_requested(enemy_id: String)

var _body: VBoxContainer
var _stamp: String = ""


func _ready() -> void:
	visible = false
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var pad: MarginContainer = MarginContainer.new()
	pad.add_theme_constant_override("margin_left", 36)
	pad.add_theme_constant_override("margin_right", 36)
	pad.add_theme_constant_override("margin_top", 48)
	pad.add_theme_constant_override("margin_bottom", 36)
	add_child(pad)
	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	pad.add_child(scroll)
	_body = VBoxContainer.new()
	_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_body.add_theme_constant_override("separation", 10)
	scroll.add_child(_body)


func open() -> void:
	visible = true
	_stamp = ""
	refresh()
	if Game.sim != null and RealmFlow.in_fight(Game.sim.state):
		fight_requested.emit(Game.sim.state.pending_fight)


func refresh() -> void:
	if _body == null or Game.sim == null or not visible:
		return
	var stamp: String = str(Game.sim.state.realm_run)
	if stamp == _stamp and _body.get_child_count() > 0:
		return
	_stamp = stamp
	for child: Node in _body.get_children():
		child.queue_free()
	_body.add_child(InkTheme.label(tr("ui.secret_realm"), 48, InkTheme.INK, true))
	_body.add_child(ShellChrome.banner("realm_map"))
	if not RealmFlow.unlocked(Game.sim.state, Game.content):
		_body.add_child(InkTheme.label(tr("ui.secret_locked"), 32, InkTheme.INK_SOFT))
		_close_button()
		return
	if not RealmFlow.active(Game.sim.state):
		_lobby()
		return
	var phase: String = str(Game.sim.state.realm_run.get("phase", ""))
	if phase == "offer":
		_offers()
	elif phase == "summary":
		_summary()
		return
	else:
		_map()
	_close_button()


func _lobby() -> void:
	var cleared: int = Game.sim.state.realm_tier_cleared
	_body.add_child(
		InkTheme.label(
			"%s %s" % [tr("ui.secret_tier"), NumberFormat.format(float(maxi(cleared, 1)))],
			32,
			InkTheme.INK
		)
	)
	for tier: int in [1, 2, 3]:
		var button: Button = InkTheme.button(
			"%s %s" % [tr("ui.secret_start"), NumberFormat.format(float(tier))]
		)
		button.disabled = tier > 1 and cleared < tier - 1
		button.pressed.connect(_start.bind(tier))
		_body.add_child(button)
	_close_button()


func _map() -> void:
	var run: Dictionary = Game.sim.state.realm_run
	_hud(run)
	var nodes: Variant = run.get("nodes", [])
	var index: int = int(run.get("index", 0))
	if typeof(nodes) == TYPE_ARRAY:
		var rows: Array = nodes
		for i: int in rows.size():
			if typeof(rows[i]) != TYPE_DICTIONARY:
				continue
			var node: Dictionary = rows[i]
			var kind: String = str(node.get("kind", ""))
			var mark: String = (
				">" if i == index else ("x" if bool(node.get("done", false)) else "-")
			)
			_body.add_child(
				InkTheme.label(
					"%s %s %s" % [mark, NumberFormat.format(float(i + 1)), tr("node.%s" % kind)],
					32,
					InkTheme.INK if i == index else InkTheme.INK_SOFT
				)
			)
	var node: Dictionary = RealmNodes.current(Game.sim.state)
	_floor_actions(str(node.get("kind", "")))
	var abandon: Button = InkTheme.button(tr("ui.secret_abandon"))
	abandon.pressed.connect(_abandon)
	_body.add_child(abandon)


func _floor_actions(kind: String) -> void:
	if kind == "combat" or kind == "elite" or kind == "boss" or kind == "fight":
		var enter: Button = InkTheme.button(tr("ui.secret_enter"))
		enter.pressed.connect(_enter)
		_body.add_child(enter)
	elif kind == "rest":
		var rest: Button = InkTheme.button(tr("ui.secret_rest"))
		rest.pressed.connect(_cmd.bind("realm_rest", {}))
		_body.add_child(rest)
	elif kind == "treasure":
		var cache: Button = InkTheme.button(tr("ui.secret_treasure"))
		cache.pressed.connect(_cmd.bind("realm_treasure", {}))
		_body.add_child(cache)
	elif kind == "merchant":
		var buy: Button = InkTheme.button(tr("ui.secret_merchant"))
		buy.pressed.connect(_cmd.bind("realm_buy", {}))
		_body.add_child(buy)
	elif kind == "event":
		var insight: Button = InkTheme.button(tr("ui.secret_event_insight"))
		insight.pressed.connect(_cmd.bind("realm_event", {"choice": "insight"}))
		_body.add_child(insight)
		var risk: Button = InkTheme.button(tr("ui.secret_event_risk"))
		risk.pressed.connect(_cmd.bind("realm_event", {"choice": "risk"}))
		_body.add_child(risk)


func _offers() -> void:
	_hud(Game.sim.state.realm_run)
	_body.add_child(InkTheme.label(tr("ui.secret_pick"), 36, InkTheme.INK, true))
	var totals: Dictionary = RelicStack.totals(Game.sim.state, Game.content)
	(
		_body
		. add_child(
			(
				InkTheme
				. label(
					(
						"%s %s  %s %s  %s %s"
						% [
							tr("ui.realm_atk"),
							NumberFormat.format(float(totals.get("atk", 1.0))),
							tr("ui.realm_hp"),
							NumberFormat.format(float(totals.get("hp", 1.0))),
							tr("ui.realm_cd"),
							NumberFormat.format(float(totals.get("cooldown", 1.0))),
						]
					),
					28,
					InkTheme.INK_SOFT
				)
			)
		)
	)
	var offers: Variant = Game.sim.state.realm_run.get("offers", [])
	if typeof(offers) != TYPE_ARRAY:
		return
	for item: Variant in offers:
		var relic_id: String = str(item)
		var row: Dictionary = Game.content.relics.get(relic_id, {})
		_body.add_child(InkTheme.label(tr(str(row.get("name_key", relic_id))), 32, InkTheme.INK))
		(
			_body
			. add_child(
				(
					InkTheme
					. label(
						(
							"%s %s  %s %s  %s %s"
							% [
								tr("ui.realm_atk"),
								NumberFormat.format(float(row.get("atk_mult", 1.0))),
								tr("ui.realm_hp"),
								NumberFormat.format(float(row.get("hp_mult", 1.0))),
								tr("ui.realm_cd"),
								NumberFormat.format(float(row.get("cooldown_mult", 1.0))),
							]
						),
						28,
						InkTheme.INK_SOFT
					)
				)
			)
		)
		var pick: Button = InkTheme.button(tr(str(row.get("name_key", relic_id))))
		pick.pressed.connect(_cmd.bind("realm_pick", {"relic_id": relic_id}))
		_body.add_child(pick)


func _summary() -> void:
	var run: Dictionary = Game.sim.state.realm_run
	_body.add_child(InkTheme.label(tr("ui.secret_summary"), 40, InkTheme.INK, true))
	var key: String = "ui.secret_cleared" if bool(run.get("cleared", false)) else "ui.secret_failed"
	_body.add_child(InkTheme.label(tr(key), 32, InkTheme.INK))
	_body.add_child(
		InkTheme.label(
			"%s %s" % [tr("ui.secret_seed"), NumberFormat.format(float(run.get("seed", 0)))],
			32,
			InkTheme.INK
		)
	)
	var close_run: Button = InkTheme.button(tr("ui.close"))
	close_run.pressed.connect(_close_run)
	_body.add_child(close_run)


func _hud(run: Dictionary) -> void:
	(
		_body
		. add_child(
			(
				InkTheme
				. label(
					(
						"%s %s  %s %s  %s %s"
						% [
							tr("ui.secret_tier"),
							NumberFormat.format(float(run.get("tier", 1))),
							tr("ui.secret_floor"),
							NumberFormat.format(float(int(run.get("index", 0)) + 1)),
							tr("ui.secret_currency"),
							NumberFormat.format(float(run.get("marks", 0.0))),
						]
					),
					28,
					InkTheme.INK_SOFT
				)
			)
		)
	)
	_body.add_child(
		InkTheme.label(
			"%s %s" % [tr("ui.secret_seed"), NumberFormat.format(float(run.get("seed", 0)))],
			28,
			InkTheme.INK_SOFT
		)
	)


func _close_button() -> void:
	var close: Button = InkTheme.button(tr("ui.close"))
	close.pressed.connect(_hide)
	_body.add_child(close)


func _start(tier: int) -> void:
	Game.send(SimCommand.new("realm_start", {"tier": tier}))
	_stamp = ""
	refresh()


func _enter() -> void:
	var result: SimResult = Game.send(SimCommand.new("realm_enter"))
	if result.ok and str(result.data.get("action", "")) == "fight":
		fight_requested.emit(str(result.data.get("enemy_id", "")))
	_stamp = ""
	refresh()


func _cmd(kind: String, payload: Dictionary) -> void:
	Game.send(SimCommand.new(kind, payload))
	_stamp = ""
	refresh()


func _abandon() -> void:
	Game.send(SimCommand.new("realm_abandon"))
	_stamp = ""
	refresh()


func _close_run() -> void:
	Game.send(SimCommand.new("realm_close"))
	_hide()


func _hide() -> void:
	visible = false
	closed.emit()
