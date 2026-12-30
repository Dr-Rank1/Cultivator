extends RefCounted

const TITLES: Dictionary = {
	"seclusion": "ui.seclusion", "pills": "ui.pills", "gifts": "ui.gifts", "wander": "ui.wander"
}

static var _span: float = 3600.0


static func open(kind: String, arg: String) -> LiveSheet:
	var title: String = Look.item_name(arg) if kind == "earn" else Ui.t(TITLES[kind])
	var fills: Dictionary = {
		"seclusion": _seclusion,
		"pills": _pills,
		"gifts": _gifts,
		"earn": _earn.bind(arg),
		"wander": _wander,
	}
	return LiveSheet.open(
		title,
		kind,
		fills[kind],
		func() -> String:
			var s: GameState = Nav.state()
			return str(
				[s.inventory, s.seclusion_remaining > 0.0, s.wander_on, Nav.dot("gifts"), _span]
			)
	)


static func _seclusion(sheet: LiveSheet) -> void:
	var s: GameState = Nav.state()
	sheet.add(Ui.center(Kit.glyph("seclusion", 140, Tokens.c("gold"))))
	sheet.add(Ui.note(Ui.t("ui.seclusion_body"), true))
	if s.seclusion_remaining > 0.0:
		var left: Label = Kit.label("", "LabelTitle", true)
		sheet.add(left)
		sheet.on_tick = func() -> void: left.text = Look.time(Nav.state().seclusion_remaining)
		sheet.act(Ui.primary(Ui.t("ui.continue"), Nav.close))
		return
	var chips: HFlowContainer = Kit.flow()
	for span: float in LifeInfo.seclusion_choices(s, Nav.db(), Look.data()["seclusion_hours"]):
		chips.add_child(Kit.filter(Look.time(span), span == _span, _set_span.bind(span)))
	sheet.add(chips)
	var pre: Dictionary = LifeInfo.seclusion_preview(s, Nav.db(), _span)
	(
		sheet
		. add(
			(
				Kit
				. panel(
					"RowCard",
					(
						Kit
						. col(
							[
								Ui.stat(
									"cultivate",
									Ui.t("ui.offline_qi"),
									"+" + Kit.num(pre["qi"]),
									"jade"
								),
								Ui.stat(
									"hourglass", Ui.t("ui.offline_age"), Look.years(pre["years"])
								),
							]
						)
					)
				)
			)
		)
	)
	sheet.act(Ui.primary(Ui.t("ui.seclude"), _seclude))


static func _set_span(span: float) -> void:
	_span = span
	LiveSheet.refresh_all()


static func _seclude() -> void:
	Nav.close_all()
	if Nav.send("start_seclusion", {"seconds": _span}).ok:
		Feel.cue("claim")


static func _pills(sheet: LiveSheet) -> void:
	var s: GameState = Nav.state()
	var ids: Array[String] = BagInfo.usable(s, Nav.db())
	if s.injured:
		sheet.add(Kit.chip(Ui.t("ui.injured_hint"), "injury", "Red"))
	var held: Label = Kit.label("", "LabelHeading")
	Crest.count(sheet, "held", held, CrestInfo.carried(s, Nav.db()), Ui.t("ui.pills_n"))
	var tox: HBoxContainer = Ui.stat("debuff", Ui.t("ui.toxicity"), "", "cinnabar-text")
	Crest.count(sheet, "tox", Ui.text_of(tox), roundf(s.toxicity))
	var lines: Array = [held, tox, Crest.bar(sheet, "bar", "BarHP", s.toxicity / 100.0)]
	lines.append(Kit.label(Ui.t("ui.pills_hint"), "LabelCaption"))
	var art: Control = Crest.art("gourd", Look.tune("crest_side"), Tokens.c("gold"))
	sheet.add(Crest.side("sect_jade", art, lines))
	var item_sheet: GDScript = load("res://ui/items/item_sheet.gd")
	for id: String in ids:
		var lead: RarityFrame = Look.slot(id, ItemBag.count(s, id), 112)
		Crest.slot_count(sheet, id, lead, ItemBag.count(s, id))
		lead.acted.connect(Nav.sheet.bind("item", id))
		var row: RewardRow = RewardRow.new(lead, Look.item_name(id), JourneyText.item_status(id))
		sheet.add(row.act(Ui.t("ui.use"), Callable(item_sheet, "use").bind(id)))
	if ids.is_empty():
		sheet.add(Ui.empty("pills", Ui.t("ui.no_pills")))
	var why: String = Nav.lock("alchemy")
	if why != "":
		sheet.add(Ui.note(why, true))
		sheet.act(Ui.primary(Ui.t("ui.to_map"), Nav.go.bind("adventure", "")))
	else:
		sheet.act(Ui.primary(Ui.t("ui.alchemy"), Nav.go.bind("alchemy", "")))


static func _gifts(sheet: LiveSheet) -> void:
	var s: GameState = Nav.state()
	sheet.add(Ui.note(Ui.t("ui.gifts_body"), true))
	var first: Dictionary = {}
	for gift: Dictionary in Honors.gifts(Nav.db()):
		var id: String = str(gift["id"])
		var status: String = Honors.gift_status(s, Nav.db(), gift)
		var lead: RarityFrame = RarityFrame.new(
			str(gift["tier"]), Kit.icon("chest_open" if status == "claimed" else "gift"), 112
		)
		lead.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var when: String = ""
		if status == "locked":
			when = Ui.t(
				"ui.reach", "%s · %s" % [Look.realm_name(id), Look.stage(id, gift["stage"])]
			)
		var row: RewardRow = RewardRow.new(lead, Look.realm_name(id), when)
		row.text_box.add_child(Look.reward_chips(gift["items"]))
		match status:
			"claimed":
				row.done()
			"ready":
				row.picked().act(Ui.t("ui.claim"), _gift.bind(gift), "ButtonClaim")
				if first.is_empty():
					first = gift
			_:
				row.body.add_child(Kit.glyph("lock", 48, Tokens.c("text-muted")))
		sheet.add(row)
	var ready: int = Nav.dot("gifts")
	if ready > 1:
		sheet.act(
			Ui.primary(
				Ui.t("ui.claim_all"),
				Nav.claim.bind("claim_all", {"id": "gifts"}, Ui.t("ui.gifts"), "")
			)
		)
	elif ready == 1:
		sheet.act(Ui.primary(Ui.t("ui.open_gift"), _gift.bind(first)))
	else:
		sheet.act(Ui.primary(Ui.t("ui.continue"), Nav.close))


static func _gift(gift: Dictionary) -> void:
	Nav.claim("gift_claim", {"id": gift["id"]}, Ui.t("ui.gifts"), str(gift["tier"]))


static func _earn(sheet: LiveSheet, id: String) -> void:
	var have: float = Nav.state().stones if id == "stones" else Nav.state().insight
	sheet.add(Look.hero(Look.badge(id, 0, 160), [Kit.label(Kit.num(floorf(have)), "LabelTitle")]))
	sheet.add(Ui.note(Ui.t("ui.earn_" + id)))
	if id == "stones":
		(
			sheet
			. act(
				(
					Kit
					. row(
						[
							Ui.button(Ui.t("ui.sell_short"), Nav.go.bind("bag", ""), "sell"),
							Ui.button(
								Ui.t("ui.mandates_short"), Nav.sheet.bind("mandates", ""), "mandate"
							),
						]
					)
				)
			)
		)
	sheet.act(Ui.primary(Ui.t("ui.to_map"), Nav.go.bind("adventure", "")))


static func _wander(sheet: LiveSheet) -> void:
	var on: bool = Nav.state().wander_on
	sheet.add(Ui.center(Kit.glyph("wander", 140, Tokens.c("jade" if on else "gold"))))
	sheet.add(Kit.label(Ui.t("ui.wander_on" if on else "ui.wander_off"), "LabelGold", true))
	sheet.add(Ui.note(Ui.t("ui.wander_body"), true))
	sheet.act(
		Ui.primary(
			Ui.t("ui.wander_stop" if on else "ui.wander_start"),
			Nav.send.bind("set_wander", {"enabled": not on})
		)
	)
