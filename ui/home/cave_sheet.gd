extends RefCounted

const LINKS: Dictionary = {
	"alchemy_furnace": ["alchemy", "ui.alchemy", "furnace"],
	"forge": ["bag", "ui.forge", "forge"],
	"library": ["techniques", "ui.techniques", "techniques"],
}


static func open(kind: String, id: String) -> LiveSheet:
	return LiveSheet.open(
		Look.named(Nav.db().cave_buildings, id),
		kind,
		_fill.bind(id),
		func() -> String:
			var s: GameState = Nav.state()
			return str(
				[
					CaveFlow.rank_of(s, id),
					HallInfo.build_block(s, Nav.db(), id),
					HallInfo.plots(s),
					ItemBag.count(s, "herbs") >= 1.0
				]
			)
	)


static func _gain(id: String, rank: int) -> String:
	var gain: Array = HallInfo.gain(Nav.db(), id, rank)
	var value: String = JourneyText.pct(gain[1]) if gain[0] == "pct" else Kit.num(gain[1])
	return Ui.t("gain." + str(gain[0]), value)


static func _fill(sheet: LiveSheet, id: String) -> void:
	var s: GameState = Nav.state()
	var db: ContentDB = Nav.db()
	var look: Array = Look.of("cave", id, [])
	var rank: int = CaveFlow.rank_of(s, id)
	var cost: Dictionary = HallInfo.next_cost(s, db, id)
	var lines: Array = [
		Kit.chip(
			Ui.t("ui.rank_of", [Kit.num(rank), Kit.num(HallInfo.max_rank(db, id))]), "", "Gold"
		),
		Ui.note(Ui.t(str(db.cave_buildings[id].get("blurb_key", "")))),
	]
	(lines[0] as Control).size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	Crest.notice(sheet, "rank", lines[0], str(rank))
	sheet.add(Look.hero(Kit.picture(Kit.art(look[0]), Vector2(240, 220)), lines))
	var gain: Array = HallInfo.gain(db, id, rank)
	var value: float = roundf(gain[1] * 100.0) if gain[0] == "pct" else float(gain[1])
	var shape: String = Ui.t("gain." + str(gain[0]))
	var gains: VBoxContainer = Kit.col(
		[Crest.stat(sheet, "gain", look[1], Ui.t("ui.now"), value, shape)]
	)
	if not cost.is_empty():
		gains.add_child(Ui.stat("up", Ui.t("ui.next_rank"), _gain(id, rank + 1), "jade"))
	sheet.add(Kit.panel("RowCard", gains))
	if id == "herb_garden" and rank > 0:
		_garden(sheet)
	if LINKS.has(id):
		var link: Array = LINKS[id]
		sheet.act(Ui.button(Ui.t(link[1]), Nav.go.bind(link[0], ""), link[2]))
	var block: String = HallInfo.build_block(s, db, id)
	if block == "ui.under_way":
		var bar: ProgressBarFancy = Ui.bar("BarGold", 0.0)
		var left: Label = Kit.label("", "LabelGold", true)
		sheet.act(left)
		sheet.act(bar)
		var inner: Callable = sheet.on_tick
		sheet.on_tick = func() -> void:
			var job: Dictionary = HallInfo.job(s, db, id)
			bar.show_ratio(float(job.get("ratio", 1.0)))
			left.text = Ui.t("ui.built_in", Look.time(float(job.get("left", 0.0))))
			if inner.is_valid():
				inner.call()
		sheet.act(Ui.primary(Ui.t("ui.continue"), Nav.close))
		return
	if cost.is_empty():
		sheet.act(Ui.primary(Ui.t("ui.continue"), Nav.close))
		return
	var tone: String = "Red" if block == "ui.need_stones" else "Gold"
	(
		sheet
		. act(
			(
				Kit
				. flow(
					[
						Kit.chip(Kit.num(cost["stones"]), "stones", tone),
						Kit.chip(Look.time(cost["seconds"]), "hourglass"),
					]
				)
			)
		)
	)
	sheet.act(
		Ui.primary(
			Ui.t("ui.cave_upgrade" if rank > 0 else "ui.cave_build"), _build.bind(id), Ui.t(block)
		)
	)


static func _garden(sheet: LiveSheet) -> void:
	var s: GameState = Nav.state()
	var timers: Dictionary = {}
	var have: bool = ItemBag.count(s, "herbs") >= 1.0
	for i: int in s.garden_plots.size():
		var row: RewardRow = RewardRow.of(
			"herb", "%s %s" % [Ui.t("ui.cave_plot"), i + 1], "", "jade"
		)
		match HallInfo.plot(s, i):
			"empty":
				row.reward("herb", "1")
				row.act(Ui.t("ui.plant"), Nav.send.bind("plant_plot", {"index": i}))
				if not have:
					row.action.block(Ui.t("ui.need_herbs"))
			"growing":
				row.note_node.visible = true
				timers[i] = row.note_node
			_:
				row.reward("herb", "+2", "Jade").picked()
				row.act(Ui.t("ui.cave_harvest"), _harvest.bind(i), "ButtonClaim")
		sheet.add(row)
	if Nav.dot("garden") > 1:
		sheet.add(
			Ui.button(
				Ui.t("ui.harvest_all"),
				Nav.claim.bind("harvest_all", {}, Ui.t("ui.cave_harvest"), ""),
				"garden",
				"ButtonClaim"
			)
		)
	sheet.on_tick = func() -> void:
		for i: int in timers:
			Ui.set_text(timers[i], Look.time(HallInfo.plot_left(s, i)))


static func _harvest(i: int) -> void:
	if Nav.send("harvest_plot", {"index": i}).ok:
		Feel.toast("%s 2" % Look.item_name("herbs"), "loot")


static func _build(id: String) -> void:
	Nav.close_all()
	if Nav.send("start_build", {"building_id": id}).ok:
		Feel.cue("claim")
		Feel.buzz("claim")
