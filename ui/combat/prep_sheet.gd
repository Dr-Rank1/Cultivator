extends RefCounted

const AIDS: Dictionary = {
	"use_pill": ["pill", "ui.prep_pill"],
	"use_talisman": ["talisman", "ui.prep_talisman"],
	"use_artifact": ["ring", "ui.prep_artifact"],
}

static var _use: Dictionary = {}


static func open(kind: String, _arg: String) -> LiveSheet:
	_use = {}
	return LiveSheet.open(
		Ui.t("ui.prep_title"),
		kind,
		_fill,
		func() -> String: return str([_use, TribulationPrep.block_key(Nav.state(), Nav.db())])
	)


static func _fill(sheet: LiveSheet) -> void:
	var s: GameState = Nav.state()
	var db: ContentDB = Nav.db()
	var next: String = db.next_realm_id(s.realm_id)
	var odds: Dictionary = TribulationPrep.preview(s, db, _use)
	var band: String = Ui.t(
		"ui.band", [JourneyText.pct(odds["low"]), JourneyText.pct(odds["high"])]
	)
	(
		sheet
		. add(
			(
				Look
				. hero(
					SealStamp.new(Look.glyph("trial"), "azure", 160),
					[
						Kit.label(Ui.t("ui.toward", Look.realm_name(next)), "LabelHeading"),
						Kit.label("%s: %s" % [Ui.t("ui.prep_estimate"), band], "LabelGold"),
						Crest.bar(sheet, "odds", "BarGold", odds["estimate"]),
					]
				)
			)
		)
	)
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
									"seal_lotus", Ui.t("ui.dao_heart"), Kit.num(roundf(s.dao_heart))
								),
								Ui.stat("seal_yinyang", Ui.t("ui.karma"), Kit.num(roundf(s.karma))),
								Ui.stat("insight", Ui.t("ui.prep_insight"), _insight(s, db)),
							],
							8
						)
					)
				)
			)
		)
	)
	if s.injured:
		sheet.add(Kit.chip(Ui.t("ui.injured_hint"), "injury", "Red"))
	var aids: Dictionary = TrialInfo.aids(s)
	for key: String in AIDS:
		var n: int = int(aids[key])
		var on: bool = bool(_use.get(key, false))
		var row: RewardRow = RewardRow.of(
			AIDS[key][0],
			Ui.t(AIDS[key][1]),
			Ui.t("ui.prep_aid", [Kit.num(n), _effect(TrialInfo.aid_effect(key, db))])
		)
		if n <= 0:
			row.locked(Ui.t("ui.held_none"))
		else:
			row.picked(on).act(
				Ui.t("ui.on" if on else "ui.off"),
				_flip.bind(key),
				"ButtonSelected" if on else "ButtonSecondary"
			)
			row.action.cue = "toggle"
		sheet.add(row)
	sheet.act(Ui.primary(Ui.t("ui.prep_begin"), _begin, Ui.t(TribulationPrep.block_key(s, db))))


static func _insight(s: GameState, db: ContentDB) -> String:
	if s.tribulation_insight <= 0:
		return Kit.num(0)
	var gain: String = _effect(TrialInfo.insight_effect(s, db))
	return Ui.t("ui.prep_insight_gain", [Kit.num(s.tribulation_insight), gain])


static func _effect(effect: Dictionary) -> String:
	if effect.has("lift"):
		return Ui.t("ui.prep_lift", JourneyText.pct(float(effect["lift"])))
	return Ui.t("ui.prep_guard", Kit.num(float(effect["seconds"])))


static func _flip(key: String) -> void:
	_use[key] = not bool(_use.get(key, false))
	LiveSheet.refresh_all()


static func _begin() -> void:
	var result: SimResult = Game.start_tribulation(_use)
	if result.ok:
		Nav.call_shell("trial")
	else:
		Feel.toast(Ui.t(result.error_key), "error")
