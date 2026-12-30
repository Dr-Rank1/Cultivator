extends RefCounted

const TITLES: Dictionary = {
	"mandates": "ui.mandates",
	"achievements": "ui.achievements",
	"rebirth": "ui.reincarnate",
	"heavens": "ui.heavens",
}
const WHERE: Dictionary = {
	"breath": "cultivate",
	"breakthrough": "cultivate",
	"qi": "cultivate",
	"brew": "alchemy",
	"guard": "training",
	"wander": "wander",
}


static func open(kind: String, arg: String) -> LiveSheet:
	match kind:
		"star":
			return LiveSheet.open(
				Ui.t("dao." + arg),
				kind,
				_star.bind(arg),
				func() -> String: return DaoTree.can_buy(Nav.state(), Nav.db(), arg)
			)
		"entry":
			var cat: String = arg.get_slice(":", 0)
			var id: String = arg.get_slice(":", 1)
			return LiveSheet.open(CodexLook.title(cat, id), kind, _entry.bind(cat, id))
		"mandates":
			GameSession.refresh_mandates()
			return LiveSheet.open(
				Ui.t(TITLES[kind]),
				kind,
				_mandates,
				func() -> String:
					var s: GameState = Nav.state()
					return str(
						[Nav.dot("mandates"), s.mandates.get("claimed"), Honors.chest_marks(s)]
					)
			)
	var fills: Dictionary = {"achievements": _feats, "rebirth": _rebirth, "heavens": _heavens}
	return LiveSheet.open(Ui.t(TITLES[kind]), kind, fills[kind])


static func _done(sheet: LiveSheet) -> void:
	sheet.act(Ui.primary(Ui.t("ui.continue"), Nav.close))


static func _star(sheet: LiveSheet, id: String) -> void:
	var s: GameState = Nav.state()
	var db: ContentDB = Nav.db()
	var block: String = DaoTree.can_buy(s, db, id)
	var page: GDScript = load("res://ui/meta/dao_page.gd")
	var text: String = page.call("effect_text", id)
	sheet.add(Look.hero(Look.emblem(StarSky.icon(id), "heaven", 160), [Kit.label(text)]))
	for need: String in DaoInfo.needs(db, id):
		var have: bool = s.dao_nodes.has(need)
		sheet.add(
			Kit.chip(
				Ui.t("ui.dao_needs", Ui.t("dao." + need)),
				"check" if have else "lock",
				"Jade" if have else "Red"
			)
		)
	if block == "error.dao_owned":
		sheet.add(Kit.chip(Ui.t("ui.dao_owned"), "check", "Jade"))
		_done(sheet)
		return
	var short: bool = s.dao_insight < MetaInfo.star_cost(db, id)
	sheet.add(
		Kit.chip(
			Ui.t("ui.dao_cost", Kit.num(MetaInfo.star_cost(db, id))),
			"dao",
			"Red" if short else "Gold"
		)
	)
	if short:
		sheet.add(Ui.note(Ui.t("ui.dao_earn"), true))
	sheet.act(Ui.primary(Ui.t("ui.dao_buy"), _buy.bind(id), Ui.t(block)))


static func _buy(id: String) -> void:
	Nav.close_all()
	var page: Control = Nav.shell.get("page")
	if page != null and page.has_method("_buy"):
		page.call("choose", id)
		page.call("_buy")


static func _mandates(sheet: LiveSheet) -> void:
	var s: GameState = Nav.state()
	var db: ContentDB = Nav.db()
	var chest: Dictionary = Honors.chest(db)
	var marks: int = Honors.chest_marks(s)
	var need: int = int(chest.get("need", 9))
	var chips: HFlowContainer = Look.reward_chips(chest["items"])
	var tally: Label = Kit.label("", "LabelGold")
	var shape: String = Crest.pattern("ui.mandate_progress", Kit.num(need))
	Crest.count(sheet, "marks", tally, marks, "%s  %s" % [Ui.t("ui.mandate_chest"), shape])
	(
		sheet
		. add(
			(
				Kit
				. panel(
					"PanelLacquer",
					(
						Look
						. hero(
							Kit.picture(Kit.art("chest"), Vector2(160, 160)),
							[
								tally,
								Crest.bar(sheet, "bar", "BarGold", float(marks) / need),
								chips,
							]
						)
					)
				)
			)
		)
	)
	sheet.add(Ui.note(Ui.t("ui.mandate_hint"), true))
	var first: String = ""
	for id: String in MetaInfo.mandate_ids(s):
		var m: Dictionary = db.mandates[id]
		var info: Dictionary = Mandates.progress(s, db, id)
		var kind: String = str(m.get("kind", ""))
		var row: RewardRow = RewardRow.of(
			str(Look.of("mandates", kind, "mandate")),
			Ui.t(str(m["name_key"])),
			Ui.t("ui.mandate_progress", [Kit.num(info["done"]), Kit.num(info["need"])])
		)
		var share: float = float(info["done"]) / float(info["need"])
		row.text_box.add_child(Crest.bar(sheet, id, "BarQi", share, 16))
		var chip: PanelContainer = Kit.chip(Kit.num(m.get("stones", 0)), "stones", "Gold")
		chip.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		row.text_box.add_child(chip)
		if info["claimed"]:
			row.done()
		elif info["ready"]:
			row.picked().act(Ui.t("ui.claim"), _claim.bind(id), "ButtonClaim")
			if first == "":
				first = id
		else:
			var where: String = WHERE.get(kind, "adventure")
			var go: Callable = (
				Nav.sheet.bind(where, "") if Nav.SHEETS.has(where) else Nav.go.bind(where, "")
			)
			row.act(Ui.t("ui.go"), go)
		sheet.add(row)
	var title: String = Ui.t("ui.mandate_chest")
	if Honors.chest_ready(s, db):
		sheet.act(
			Ui.primary(Ui.t("ui.open_chest"), Nav.claim.bind("chest_claim", {}, title, "earth"))
		)
	elif Nav.dot("mandates") > 1:
		sheet.act(
			Ui.primary(
				Ui.t("ui.claim_all"),
				Nav.claim.bind("claim_all", {"id": "mandates"}, Ui.t("ui.mandates"), "")
			)
		)
	elif first != "":
		sheet.act(Ui.primary(Ui.t("ui.claim"), _claim.bind(first)))
	else:
		_done(sheet)


static func _claim(id: String) -> void:
	if Nav.send("mandate_claim", {"mandate_id": id}).ok:
		var pay: float = float(Nav.db().mandates[id].get("stones", 0))
		Nav.celebrate(
			{
				"kind": "loot",
				"title": Ui.t("ui.mandates"),
				"items": {"stones": pay},
				"tier": "spirit"
			}
		)


static func _feats(sheet: LiveSheet) -> void:
	var s: GameState = Nav.state()
	var db: ContentDB = Nav.db()
	var got: int = MetaInfo.earned(s, db)
	var total: int = db.achievements.size()
	var next: String = CrestInfo.next_feat(s, db)
	var aim: String = Ui.t("ui.feats_all")
	if next != "":
		aim = Ui.t("ui.feat_next", Look.named(db.achievements, next))
	var ratio: float = float(got) / maxf(total, 1.0)
	var tally: Label = Kit.label("", "LabelTitle")
	var shape: String = Crest.pattern("ui.mandate_progress", Kit.num(total))
	Crest.count(Crest.memory(), "feats", tally, got, shape)
	var lines: Array = [
		tally,
		Kit.label(Ui.t("ui.feats_n"), "LabelGold"),
		Kit.label(aim, "LabelCaption"),
	]
	var art: Control = Crest.glyph("achievement", Look.tune("crest_side"), "gold", ratio)
	sheet.add(Crest.side("azure_peaks", art, lines))
	for id: String in MetaInfo.achievements(s, db):
		var a: Dictionary = db.achievements[id]
		var row: RewardRow = RewardRow.of("achievement", Ui.t(str(a["name_key"])))
		if bool(s.achievements.get(id, false)):
			row.body.add_child(SealStamp.new("check", "jade", 72))
		else:
			row.lead.modulate.a = Tokens.px("dim")
			row.reward("stones", Kit.num(float(a.get("stones", 0))))
		sheet.add(row)
	_done(sheet)


static func _rebirth(sheet: LiveSheet) -> void:
	var s: GameState = Nav.state()
	var sum: Dictionary = Reincarnation.summary(s, Nav.db())
	sheet.add(Ui.center(SealStamp.new(Look.glyph("rebirth"), "azure", 160)))
	sheet.add(Ui.note(Ui.t("ui.rebirth_body"), true))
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
									"dao",
									Ui.t("ui.dao_insight"),
									"+" + Kit.num(floorf(sum["insight_gain"]))
								),
								Ui.stat("cultivate", Ui.t("ui.realm"), Look.realm_name(s.realm_id)),
								Ui.stat(
									"hourglass", Ui.t("ui.age"), Look.years(floorf(s.age_years))
								),
							]
						)
					)
				)
			)
		)
	)
	sheet.act(
		Ui.primary(
			Ui.t("ui.reincarnate"),
			Nav.confirm.bind(
				Ui.t("ui.reincarnate"),
				Ui.t("ui.rebirth_ask"),
				Ui.t("ui.reincarnate"),
				ShellFlow.rebirth.bind("reincarnate")
			)
		)
	)


static func _heavens(sheet: LiveSheet) -> void:
	sheet.add(Ui.center(SealStamp.new(Look.glyph("heaven"), "gold", 160)))
	sheet.add(Ui.note(Ui.t("ui.heavens_hint"), true))
	for row: Dictionary in Nav.db().drops.get("heavens", []):
		sheet.add(RewardRow.of("heavens", Ui.t(str(row["name_key"]))).locked(Ui.t("ui.sealed")))
	_done(sheet)


static func _entry(sheet: LiveSheet, cat: String, id: String) -> void:
	var lines: Array = []
	for text: String in CodexLook.facts(cat, id):
		lines.append(Kit.label(text, "LabelGold" if lines.is_empty() else "LabelMuted"))
	sheet.add(Look.hero(CodexLook.slot(cat, id, true, 200), lines))
	if cat == "enemies":
		sheet.act(Ui.primary(Ui.t("ui.spar"), Nav.fight.bind(id)))
	else:
		_done(sheet)
