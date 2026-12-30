extends Page

const TABS: Array[String] = ["board", "master", "shop"]
const GLYPHS: Dictionary = {"hunt": "hunt", "deliver": "bag", "escort": "guard"}

var _tab: String = "board"
var _pick: String = ""
var _offer: String = ""
var _art: TextureRect
var _head: VBoxContainer
var _timer: Label


func build() -> void:
	_pick = db().sects.keys()[0]
	_art = backdrop("sect_azure", 0.6)
	_head = Kit.col([], 8)
	body.add_child(_head)
	scroller()


func signature() -> String:
	var s: GameState = st()
	return str(
		[
			s.sect_id,
			s.sect_rank,
			s.contribution,
			s.sect_board,
			s.sect_mission,
			s.sect_mission_left_s > 0.0,
			s.known_techniques.size(),
			HallInfo.first_mission(s, db()),
			_tab,
			_pick,
			_offer
		]
	)


func fill() -> void:
	Kit.clear(_head)
	_timer = null
	var id: String = st().sect_id if st().sect_id != "" else _pick
	_art.texture = Look.night(Look.of("sects", id, [])[0])
	if st().sect_id == "":
		_preview()
		return
	_banner(id)
	match _tab:
		"board":
			_board()
		"master":
			_master()
		_:
			_shop()


func focus(target: String) -> void:
	if db().techniques.has(target):
		_set_tab("master")


func _set_tab(tab: String) -> void:
	_tab = tab
	refresh()


func _choose(id: String) -> void:
	_pick = id
	refresh()


func _face(id: String, extent: float) -> Control:
	return Ui.portrait(ArtCatalog.portrait(Look.of("sects", id, [])[1]), extent)


func _preview() -> void:
	_head.add_child(Kit.label(tr("ui.sect_preview"), "LabelTitle", true))
	var mark: SealStamp = SealStamp.new(Look.of("sects", _pick, [])[2], "red", 120)
	var crest: Control = Crest.stage(mark, 240, Tokens.c("gold"), 0.5)
	crest.size_flags_vertical = Control.SIZE_EXPAND_FILL
	list.add_child(crest)
	(list.get_parent() as Control).size_flags_vertical = Control.SIZE_EXPAND_FILL
	for id: String in db().sects:
		var sect: Dictionary = db().sects[id]
		var row: RewardRow = RewardRow.new(
			_face(id, 160), Look.named(db().sects, id), tr(str(sect["master_key"]))
		)
		row.text_box.add_child(Kit.label(tr(str(sect["perk_key"])), "LabelChipGood"))
		if id == _pick:
			row.text_box.add_child(Kit.label(tr(str(sect["blurb_key"])), "LabelCaption"))
			row.text_box.add_child(Kit.label(tr(str(sect["cost_key"])), "LabelChipBad"))
			row.picked()
			row.body.add_child(SealStamp.new(Look.of("sects", id, [])[2], "red", 72))
		else:
			row.act(tr("ui.choose"), _choose.bind(id))
		list.add_child(row)
	foot.add_child(
		Kit.pad(Ui.primary(Kit.tr_f("ui.join_n", Look.named(db().sects, _pick)), _join), 60)
	)


func _join() -> void:
	if Nav.send("join_sect", {"sect_id": _pick}).ok:
		(
			Nav
			. celebrate(
				{
					"kind": "achievement",
					"title": Look.named(db().sects, _pick),
					"sub": tr("sect.rank_0"),
					"icon": "sect",
				}
			)
		)


func _banner(id: String) -> void:
	var s: GameState = st()
	(list.get_parent() as Control).size_flags_vertical = Control.SIZE_FILL
	var next: float = HallInfo.next_rank(s, db())
	var pay: HBoxContainer = Ui.stat("rank", tr("ui.sect_contrib"), "")
	var shape: String = "%s / " + Kit.num(next) if next > 0.0 else "%s"
	Crest.count(self, "pay", Ui.text_of(pay), s.contribution, shape)
	var lines: Array = [
		Kit.label(Look.named(db().sects, id), "LabelHeading"),
		Kit.label(tr("sect.rank_%d" % s.sect_rank), "LabelGold"),
		pay,
		Crest.bar(self, "bar", "BarGold", s.contribution / next if next > 0.0 else 1.0),
	]
	_head.add_child(Kit.panel("PanelLacquer", Look.hero(_face(id, 140), lines)))
	var chips: HFlowContainer = Kit.flow([], 8)
	for tab: String in TABS:
		var chip: FeelButton = Kit.filter(tr("ui.sect_" + tab), tab == _tab, _set_tab.bind(tab))
		chip.set_dot(Nav.dot({"board": "escort", "master": "learn"}.get(tab, "")))
		chips.add_child(chip)
	_head.add_child(chips)


func _pay(row: RewardRow, amount: float, tone: String = "Gold") -> void:
	var chip: PanelContainer = Kit.chip(Kit.num(amount), "rank", tone)
	chip.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	row.text_box.add_child(chip)


func _board() -> void:
	var s: GameState = st()
	if s.sect_mission != "":
		var live: RewardRow = RewardRow.of(
			"mission", Look.named(db().sect_missions, s.sect_mission), tr("ui.cave_ready")
		)
		live.picked()
		if Claims.escort_ready(s, db()):
			live.act(tr("ui.claim"), SectActs.claim, "ButtonClaim")
		else:
			_timer = live.note_node
		list.add_child(live)
	for id: String in s.sect_board:
		if id == s.sect_mission:
			continue
		var m: Dictionary = SectMissions.record(db(), id)
		var kind: String = str(m.get("kind", ""))
		var lead: Control
		var note: String = tr("mission_kind." + kind)
		if kind == "hunt":
			lead = Look.foe(str(m.get("enemy_id", "")))
		elif kind == "deliver":
			lead = Look.badge(str(m.get("item_id", "")))
			var have: float = floorf(ItemBag.count(s, str(m.get("item_id", ""))))
			note += " · %s/%s" % [Kit.num(have), Kit.num(m.get("amount", 1))]
		else:
			lead = Look.emblem(GLYPHS.get(kind, "mission"), "spirit")
			if kind == "escort":
				note += " · " + Look.time(m.get("seconds", 12))
		var row: RewardRow = RewardRow.new(lead, tr(str(m["name_key"])), note)
		_pay(row, m.get("contribution", 0))
		row.act(tr("ui.start"), SectActs.start.bind(id))
		row.action.block(Ui.t(HallInfo.mission_block(s, db(), id)))
		list.add_child(row)
	var foe: String = str(db().sects[s.sect_id].get("rival_id", ""))
	var rival: RewardRow = RewardRow.new(Look.foe(foe), tr("ui.sect_rival"), tr("enemy." + foe))
	_pay(rival, HallInfo.rival_pay(db()))
	rival.act(tr("ui.fight"), SectActs.rival)
	list.add_child(rival)
	(
		list
		. add_child(
			(
				Kit
				. row(
					[
						Ui.button(
							tr("ui.new_missions"), Nav.send.bind("refresh_board", {}), "auto"
						),
						Ui.button(tr("ui.sect_leave"), SectActs.leave, "flee", "ButtonDanger"),
					]
				)
			)
		)
	)
	var first: String = HallInfo.first_mission(s, db())
	var act: FeelButton
	if Claims.escort_ready(s, db()):
		act = Ui.primary(tr("ui.claim"), SectActs.claim)
	elif first != "":
		act = Ui.primary(tr("ui.take_mission"), SectActs.start.bind(first))
	elif s.sect_mission != "":
		act = Ui.primary(tr("ui.take_mission"), SectActs.start.bind(""), tr("error.mission_busy"))
	else:
		act = Ui.primary(tr("ui.new_missions"), Nav.send.bind("refresh_board", {}))
	foot.add_child(Kit.pad(act, 100))


func _master() -> void:
	var s: GameState = st()
	var open: Array[String] = Claims.learnable(s, db())
	var lesson: String = CrestInfo.lesson(s, db())
	if lesson != "":
		list.add_child(SectActs.lesson(lesson))
	for id: String in HallInfo.of_sect(s, db().techniques):
		if id == lesson:
			continue
		var tech: Dictionary = db().techniques[id]
		var row: RewardRow = RewardRow.new(
			Look.badge(id), Look.item_name(id), JourneyText.technique(id)
		)
		var need: int = int(tech.get("rank_needed", 0))
		var cost: float = float(tech.get("learn_cost", 0))
		if s.known_techniques.has(id):
			row.done()
		elif s.sect_rank < need:
			row.locked(Kit.tr_f("ui.reach", tr("sect.rank_%d" % need)))
		else:
			var block: String = HallInfo.price_block(s, need, cost)
			_pay(row, cost, "Gold" if block == "" else "Red")
			row.act(tr("ui.sect_learn"), SectActs.learn.bind(id))
			row.action.block(Ui.t(block))
		list.add_child(row)
	if open.is_empty():
		foot.add_child(Kit.pad(Ui.primary(tr("ui.sect_board"), _set_tab.bind("board")), 100))
	else:
		foot.add_child(
			Kit.pad(
				Ui.primary(
					Kit.tr_f("ui.learn_n", Look.item_name(open[0])), SectActs.learn.bind(open[0])
				),
				60
			)
		)


func _shop() -> void:
	var s: GameState = st()
	var grid: GridContainer = Kit.grid(2)
	list.add_child(grid)
	var offer: String = ""
	for id: String in HallInfo.of_sect(s, db().sect_shop):
		var row: Dictionary = db().sect_shop[id]
		var need: int = int(row.get("rank", 0))
		var block: String = HallInfo.price_block(s, need, float(row.get("cost", 0)))
		var item: String = str(row.get("item_id", ""))
		if block == "" and (offer == "" or id == _offer):
			offer = id
		var art: RarityFrame = Look.slot(item, float(row.get("amount", 1)), 144)
		art.acted.connect(_choose_offer.bind(id, item))
		art.set_locked(block == "error.sect_rank")
		var price: String = Kit.num(row.get("cost", 0))
		if block == "error.sect_rank":
			price = tr("sect.rank_%d" % need)
		var buy: FeelButton = Ui.button(price, SectActs.buy.bind(id), "rank")
		buy.accessibility_name = "%s %s" % [tr("ui.shop_buy"), tr(str(row["name_key"]))]
		buy.block(Ui.t(block))
		var card: PanelContainer = Kit.panel(
			"RowCard",
			Kit.col([art, Kit.label(tr(str(row["name_key"])), "LabelChip", true), buy], 8)
		)
		card.custom_minimum_size.x = 480
		grid.add_child(card)
	if offer == "":
		foot.add_child(Kit.pad(Ui.primary(tr("ui.sect_board"), _set_tab.bind("board")), 100))
		return
	var at: int = HallInfo.of_sect(s, db().sect_shop).find(offer)
	(grid.get_child(at) as Control).theme_type_variation = "RowCardOn"
	var buy_it: String = Kit.tr_f("ui.buy_n", Look.named(db().sect_shop, offer))
	foot.add_child(Kit.pad(Ui.primary(buy_it, SectActs.buy.bind(offer)), 60))


func _choose_offer(id: String, item: String) -> void:
	Feel.toast(JourneyText.item_use(item), "info")
	_offer = id
	refresh()


func tick() -> void:
	if _timer != null:
		Ui.set_text(_timer, Look.time(st().sect_mission_left_s))
