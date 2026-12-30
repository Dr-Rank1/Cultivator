extends Page

const ACTS: Dictionary = {
	"rest": ["ui.secret_rest", "realm_rest"],
	"treasure": ["ui.secret_treasure", "realm_treasure"],
}
const STATS: Dictionary = {
	"atk": "ui.realm_atk",
	"hp": "ui.realm_hp",
	"cooldown": "ui.realm_cd",
	"taken": "ui.realm_taken",
	"heal": "ui.realm_heal",
}

var _tier: int = 0
var _relic: String = ""
var _seed: String = ""
var _hud: VBoxContainer
var _marks: Label
var _where: Label
var _hp: ProgressBarFancy
var _stage: Control


func build() -> void:
	backdrop("realm_map", 0.45)
	add_child(Ui.fade(Tokens.c("ink-night", 0.95), 0.55, 1.0))
	move_child(get_child(-1), 2)
	header(tr("ui.secret_realm"))
	_tier = RealmInfo.best_tier(st())
	_where = Kit.label("", "LabelGold")
	_marks = Kit.line("", "LabelGold")
	_hp = Ui.bar("BarHP", 1.0)
	_hud = (
		Kit
		. col(
			[
				Kit.row([_where, Kit.glyph("coins", 40, Tokens.c("gold")), _marks]),
				Kit.row([Kit.glyph("heart", 40, Tokens.c("cinnabar-text")), _hp]),
			],
			12
		)
	)
	body.add_child(Kit.panel("PanelLacquer", _hud))
	_stage = Ui.area()
	body.add_child(_stage)
	footer()


func signature() -> String:
	return str([st().realm_run, _tier, _relic])


func fill() -> void:
	Kit.clear(_stage)
	Kit.clear(foot)
	var run: Dictionary = st().realm_run
	var phase: String = RealmInfo.phase(st())
	(_hud.get_parent() as Control).visible = phase in ["map", "fight", "offer"]
	var where: Array = [run.get("tier", 1), RealmInfo.index(st()) + 1, run.get("floors", 0)]
	Ui.set_text(_where, Kit.tr_f("ui.realm_where", where.map(Kit.num)))
	Ui.count(_marks, float(run.get("marks", 0.0)))
	_hp.show_ratio(float(run.get("hp_ratio", 1.0)))
	match phase:
		"map", "fight":
			_map()
		"offer":
			_offers()
		"summary":
			_summary(run)
		_:
			_lobby()


func _column() -> VBoxContainer:
	var col: VBoxContainer = Kit.col([], 16)
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	var pad: MarginContainer = Kit.pad(col, 0, 8, 24)
	pad.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_stage.add_child(Kit.fill(Kit.scroll(pad)))
	return col


func _lobby() -> void:
	var col: VBoxContainer = _column()

	col.add_child(Ui.center(SealStamp.new(Look.glyph("heaven"), "azure", 240)))
	col.add_child(Kit.panel("PanelLacquer", Kit.label(tr("ui.realm_pitch"), "LabelBody", true)))
	col.add_child(Kit.label(tr("ui.realm_payout"), "LabelHeading", true))
	col.add_child(Look.rewards(RealmInfo.payout(db())))
	var tiers: HBoxContainer = Kit.row([], 16, true)
	for tier: int in RealmInfo.TIERS:
		var chip: FeelButton = Kit.filter(
			"%s %s" % [tr("ui.secret_tier"), Kit.num(tier)],
			tier == _tier,
			_set_tier.bind(tier),
			"" if RealmInfo.tier_open(st(), tier) else "lock"
		)
		if not RealmInfo.tier_open(st(), tier):
			chip.block(Kit.tr_f("ui.realm_clear_first", Kit.num(tier - 1)))
		tiers.add_child(chip)
	col.add_child(tiers)
	var field: LineEdit = Kit.field(tr("ui.secret_seed_hint"))
	field.max_length = 9
	field.virtual_keyboard_type = LineEdit.KEYBOARD_TYPE_NUMBER
	field.text = _seed
	field.text_changed.connect(func(v: String) -> void: _seed = v)
	col.add_child(field)
	foot.add_child(Ui.primary(tr("ui.secret_start"), _start.bind(_tier, -1)))


func _set_tier(tier: int) -> void:
	_tier = tier
	refresh()


func _start(tier: int, run_seed: int) -> void:
	var typed: String = _seed.strip_edges()
	if run_seed < 0:
		run_seed = int(typed) if typed.is_valid_int() else 0
	if RealmInfo.phase(st()) == "summary":
		Game.send(SimCommand.new("realm_close"))
	_seed = ""
	Nav.send("realm_start", {"tier": tier, "seed": run_seed})


func _map() -> void:
	var floors: Array[Dictionary] = RealmInfo.floors(st())
	var at: int = RealmInfo.index(st())
	var route: RouteLayer = RouteLayer.new()
	route.fog = false
	_stage.add_child(route)
	for i: int in floors.size():
		route.points.append(_spot(i, floors.size()))
	route.reveal(float(at) / maxf(floors.size() - 1, 1.0))
	for i: int in floors.size():
		var kind: String = str(floors[i]["kind"])
		var side: float = 152.0 if i == at else (120.0 if kind == "boss" else 96.0)
		var box: Vector2 = Vector2(side, side)
		if i == at:
			var glow: TextureRect = Kit.glow(Tokens.c("gold"))
			_stage.add_child(Kit.pin(glow, route.points[i], box * 2.6))
			Ui.pulse(glow, 0.5, 1.0)
		var disc: TextureRect = Kit.picture(Kit.tex("round_on" if i == at else "round"))
		var tone: String = "cinnabar-text" if kind in ["boss", "elite"] else "gold"
		disc.add_child(
			Kit.fill(Kit.glyph("check" if i < at else _glyph(kind), 0, Tokens.c(tone)), side * 0.24)
		)
		disc.modulate.a = 0.5 if i < at else 1.0
		_stage.add_child(Kit.pin(disc, route.points[i], box))
	var node: Dictionary = RealmNodes.current(st())
	var now: String = RealmInfo.kind(st())
	var foe: String = str(node.get("enemy_id", ""))
	var lead: RarityFrame = Look.foe(foe) if foe != "" else Look.emblem(_glyph(now), "earth")
	var title: String = tr("enemy." + foe) if foe != "" else tr("node." + now)
	var row: RewardRow = RewardRow.new(lead, title, tr("ui.floor_" + now))
	var quit: FeelButton = FeelButton.round_icon(
		"flee", tr("ui.secret_abandon"), _abandon, 96, false
	)
	quit.mark.self_modulate = Tokens.c("cinnabar-text")
	quit.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.body.add_child(quit)
	foot.add_child(row)
	_actions(now)


## Three floors to a row, snaking upward.
func _spot(i: int, total: int) -> Vector2:
	var row: int = floori(i / 3.0)
	var rows: int = ceili(total / 3.0)
	var col: int = i % 3 if row % 2 == 0 else 2 - i % 3
	var k: float = float(row) / maxf(rows - 1, 1.0)
	return Vector2(0.18 + 0.32 * col, lerpf(0.88, 0.12, k) - 0.03 * (i % 3))


func _glyph(kind: String) -> String:
	return str(Look.of("nodes", kind, "attack"))


func _actions(kind: String) -> void:
	if RealmInfo.is_fight(kind):
		foot.add_child(Ui.primary(tr("ui.secret_enter"), _enter))
	elif ACTS.has(kind):
		foot.add_child(Ui.primary(tr(ACTS[kind][0]), _do.bind(ACTS[kind][1], {})))
	elif kind == "merchant":
		var why: String = "" if RealmNodes.can_buy(st(), db()) else tr("error.realm_marks")
		var buy: String = Kit.tr_f("ui.secret_buy", Kit.num(RealmInfo.price(db())))
		foot.add_child(Ui.primary(buy, _do.bind("realm_buy", {}), why))
		foot.add_child(Ui.button(tr("ui.secret_leave"), _do.bind("realm_leave", {}), "next"))
	elif kind == "event":
		var learn: FeelButton = Ui.primary(
			tr("ui.secret_event_insight"), _do.bind("realm_event", {"choice": "insight"})
		)
		var risk: FeelButton = Ui.button(
			tr("ui.secret_event_risk"), _do.bind("realm_event", {"choice": "risk"}), "coins"
		)
		foot.add_child(Kit.row([Ui.expand(learn), risk]))


func _do(kind: String, payload: Dictionary) -> void:
	if Nav.send(kind, payload).ok:
		Feel.cue("claim")


func _enter() -> void:
	if RealmFlow.in_fight(st()):
		Nav.fight(st().pending_fight)
		return
	var result: SimResult = Game.send(SimCommand.new("realm_enter"))
	if result.ok:
		Nav.travel(result.data)


func _abandon() -> void:
	Nav.confirm(
		tr("ui.secret_abandon"),
		tr("ui.realm_abandon_body"),
		tr("ui.secret_abandon"),
		_do.bind("realm_abandon", {})
	)


func _offers() -> void:
	var col: VBoxContainer = _column()
	var ids: Array[String] = RealmInfo.offers(st())
	if not ids.has(_relic):
		_relic = ids[0] if not ids.is_empty() else ""
	col.add_child(Kit.label(tr("ui.secret_pick"), "LabelHeading", true))
	var have: Dictionary = RealmInfo.totals(st(), db())
	if not have.is_empty():
		col.add_child(_chips(have))
	for id: String in ids:
		var row: RewardRow = RewardRow.new(_relic_art(id), Look.named(db().relics, id))
		var chips: HFlowContainer = _chips(RealmInfo.relic(db(), id))
		chips.alignment = FlowContainer.ALIGNMENT_BEGIN
		if RealmInfo.matches_root(st(), db(), id):
			chips.add_child(Kit.chip(tr("ui.realm_root"), "sparkle", "Gold"))
		row.text_box.add_child(chips)
		row.picked(id == _relic)
		col.add_child(Ui.tap(row, Look.named(db().relics, id), _pick.bind(id)))
	var owned: Array[String] = RelicStack.owned(st())
	if not owned.is_empty():
		var held: HFlowContainer = Kit.flow([], 8)
		for id: String in owned:
			held.add_child(_relic_art(id, 96))
		col.add_child(Ui.note(tr("ui.realm_held"), true))
		col.add_child(held)
	foot.add_child(Ui.primary(tr("ui.realm_take"), _do.bind("realm_pick", {"relic_id": _relic})))


func _pick(id: String) -> void:
	_relic = id
	refresh()


func _relic_art(id: String, extent: float = 128) -> RarityFrame:
	var element: String = str(db().relics.get(id, {}).get("element", ""))
	var art: RarityFrame = Look.emblem("el_" + element, "spirit", extent)
	art.art_node.self_modulate = Tokens.element(element)
	return art


func _chips(deltas: Dictionary) -> HFlowContainer:
	var box: HFlowContainer = Kit.flow([], 8)
	for stat: String in deltas:
		var v: float = deltas[stat]
		var text: String = (
			"%s %s%s"
			% [
				tr(STATS[stat]),
				"+" if v > 0.0 else "-",
				Kit.tr_f("ui.pct", JourneyText.pct(absf(v)))
			]
		)
		box.add_child(Kit.delta(text, RealmInfo.good(stat, v)))
	return box


func _summary(run: Dictionary) -> void:
	var col: VBoxContainer = _column()
	var won: bool = bool(run.get("cleared", false))

	col.add_child(
		Ui.center(
			SealStamp.new(Look.glyph("win" if won else "lose"), "red" if won else "azure", 280)
		)
	)
	col.add_child(
		Kit.label(tr("ui.secret_cleared" if won else "ui.secret_failed"), "LabelTitle", true)
	)
	var items: Dictionary = LifeInfo.loot_items(run)
	for id: String in LifeInfo.loot_taught(run):
		items[id] = 1.0
	if not items.is_empty():
		col.add_child(Look.rewards(items))
	col.add_child(Ui.note("%s %d" % [tr("ui.secret_seed"), int(run.get("seed", 0))], true))
	foot.add_child(Ui.primary(tr("ui.continue"), _do.bind("realm_close", {})))
	foot.add_child(
		Ui.button(
			tr("ui.secret_replay"),
			_start.bind(int(run.get("tier", 1)), int(run.get("seed", 0))),
			"rebirth"
		)
	)
