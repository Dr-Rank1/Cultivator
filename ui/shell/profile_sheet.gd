extends RefCounted


static func open(kind: String, _arg: String) -> LiveSheet:
	var sign: Callable = func() -> String: return str(Honors.worn(Nav.state(), Nav.db()))
	if kind == "titles":
		return LiveSheet.open(Ui.t("ui.titles"), kind, _titles, sign)
	return LiveSheet.open(Ui.t("ui.profile"), kind, _profile, sign)


static func _profile(sheet: LiveSheet) -> void:
	var s: GameState = Nav.state()
	var db: ContentDB = Nav.db()
	var worn: Dictionary = Honors.worn(s, db)
	(
		sheet
		. add(
			(
				Look
				. hero(
					Look.my_seal(160),
					[
						Kit.label(s.cultivator_name, "LabelHeading"),
						Kit.label(Ui.t(str(worn.get("name_key", ""))), "LabelGold"),
						Ui.note(
							(
								"%s · %s"
								% [
									Look.realm_name(s.realm_id),
									Look.stage(s.realm_id, s.stage_index)
								]
							)
						),
					]
				)
			)
		)
	)
	var roots: HBoxContainer = Kit.row([], 8, true)
	for i: int in CombatMath.ELEMENTS.size():
		var cell: VBoxContainer = Kit.col(
			[ElementGlyph.new(CombatMath.ELEMENTS[i], 64), Kit.line(Kit.num(s.root_weights[i]))], 4
		)
		roots.add_child(cell)
	var total: Dictionary = BagInfo.totals(s, db)
	var life: String = "%s / %s" % [Kit.num(floorf(s.age_years)), Kit.num(floorf(s.lifespan_years))]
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
								Kit.label(
									Ui.t("ui.root_n", Ui.t("tier." + s.root_tier)),
									"LabelGold",
									true
								),
								roots,
								Ui.stat("hourglass", Ui.t("ui.lifespan"), life),
								Ui.bar("BarGold", LifeInfo.life_left(s), 16),
								Ui.stat("attack", Ui.t("stat.atk"), Kit.num(roundf(total["atk"]))),
								Ui.stat("heart", Ui.t("stat.hp"), Kit.num(roundf(total["hp"]))),
								Ui.stat("seal_yinyang", Ui.t("ui.karma"), Kit.num(roundf(s.karma))),
								Ui.stat(
									"seal_lotus", Ui.t("ui.dao_heart"), Kit.num(roundf(s.dao_heart))
								),
								Ui.stat(
									"ranking",
									Ui.t("ui.rankings"),
									Ui.t("ui.rank_n", Kit.num(Rankings.rank(s, db)))
								),
								Ui.stat(
									"rebirth", Ui.t("ui.origin"), Ui.t("origin." + s.origin_id)
								),
							],
							12
						)
					)
				)
			)
		)
	)
	if not s.last_life.is_empty():
		var past: Dictionary = s.last_life
		sheet.add(
			(
				RewardRow
				. of(
					"rebirth",
					Ui.t("ui.last_life"),
					(
						"%s · %s"
						% [past.get("name", ""), Look.realm_name(str(past.get("realm_id", "")))]
					)
				)
				. reward("dao", "+" + Kit.num(floorf(float(past.get("insight_gain", 0)))))
			)
		)
	(
		sheet
		. act(
			(
				Kit
				. row(
					[
						Ui.button(Ui.t("ui.titles"), Nav.sheet.bind("titles", ""), "achievement"),
						Ui.button(Ui.t("ui.ranks_short"), Nav.go.bind("rankings", ""), "ranking"),
					]
				)
			)
		)
	)
	sheet.act(Ui.primary(Ui.t("ui.settings"), Nav.sheet.bind("settings", "")))


static func _titles(sheet: LiveSheet) -> void:
	var s: GameState = Nav.state()
	var db: ContentDB = Nav.db()
	var now: Dictionary = Honors.worn(s, db)
	var worn: String = str(now.get("id", ""))
	var got: int = CrestInfo.titles_earned(s, db)
	var total: int = Honors.titles(db).size()
	var side: float = Look.tune("crest_side")
	var art: Control = Crest.stage(Look.my_seal(side * 0.6), side, Tokens.c("gold"), 0.6)
	var tally: Label = Kit.label("", "LabelCaption")
	var shape: String = Crest.pattern("ui.titles_n", Kit.num(total))
	Crest.count(Crest.memory(), "titles", tally, got, shape)
	var lines: Array = [
		Kit.label(Ui.t("ui.worn"), "LabelChipGood"),
		Kit.label(Ui.t(str(now.get("name_key", ""))), "LabelHeading"),
		tally,
		Crest.bar(Crest.memory(), "titles_bar", "BarGold", float(got) / maxf(total, 1.0)),
	]
	sheet.add(Crest.side("sect_azure", art, lines))
	if sheet.body.has_meta("worn"):
		Feel.punch(art, 1.3, 0.35)
	sheet.body.set_meta("worn", worn)
	for t: Dictionary in Honors.titles(db):
		var id: String = str(t["id"])
		var row: RewardRow = RewardRow.new(
			SealStamp.new(str(t["seal"]), str(t["tone"]), 96), Ui.t(str(t["name_key"]))
		)
		if id == worn:
			row.picked().reward("check", Ui.t("ui.worn"), "Jade")
		elif Honors.earned(s, t):
			row.act(Ui.t("ui.wear"), Nav.send.bind("title_set", {"id": id}))
		else:
			row.locked(Ui.t("ui.earn_feat", Look.named(db.achievements, str(t["achievement"]))))
		sheet.add(row)
	sheet.act(Ui.primary(Ui.t("ui.continue"), Nav.close))
