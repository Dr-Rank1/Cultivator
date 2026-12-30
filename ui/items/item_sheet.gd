extends RefCounted


static func open(_kind: String, id: String) -> LiveSheet:
	return LiveSheet.open(
		Look.item_name(id),
		"item",
		_fill.bind(id),
		func() -> String: return str([ItemBag.count(Nav.state(), id), Nav.state().injured])
	)


static func _fill(sheet: LiveSheet, id: String) -> void:
	var s: GameState = Nav.state()
	var db: ContentDB = Nav.db()
	var have: float = ItemBag.count(s, id)
	if have <= 0.0:
		sheet.close.call_deferred()
		return
	var item: Dictionary = db.items.get(id, {})
	var chips: HFlowContainer = Kit.flow(
		[Kit.chip(Ui.t("rarity." + Look.tier(id)), "", "Gold"), Kit.chip("x" + Kit.num(have))], 8
	)
	chips.alignment = FlowContainer.ALIGNMENT_BEGIN
	sheet.add(Look.hero(Look.badge(id, 0, 200), [chips, Kit.label(JourneyText.item_status(id))]))
	var usable: bool = Consumables.usable(db, id)
	if usable and str(item.get("kind", "")) == "pill":
		var pre: Dictionary = AlchemyFlow.preview_use(s, db, id)
		var tox: Control = Look.toxicity(pre["toxicity"], pre["next_toxicity"], sheet)
		sheet.add(Kit.panel("RowCard", tox))
		if bool(pre["injury_risk"]):
			sheet.add(Kit.label(Ui.t("ui.injury_risk"), "LabelBad"))
		elif bool(pre["warn"]):
			sheet.add(Kit.label(Ui.t("ui.toxicity_warn"), "LabelBad"))
	var worth: String = Kit.num(Consumables.sell_value(db, id) * have)
	sheet.act(Ui.button(Ui.t("ui.sell", worth), _ask_sell.bind(id, worth), "sell"))
	if usable:
		sheet.act(Ui.primary(Ui.t("ui.use"), use.bind(id)))
		return
	var recipe: String = BagInfo.recipe_for(db, id)
	var source: String = NextGoal.source_of(s, db, id)
	if recipe != "" and Nav.lock("alchemy") == "":
		sheet.act(Ui.primary(Ui.t("ui.brew_more"), Nav.go.bind("alchemy", recipe)))
	elif source != "":
		sheet.act(Ui.primary(Ui.t("ui.find_more"), Nav.go.bind("adventure", source)))
	elif Nav.lock("alchemy") == "":
		sheet.act(Ui.primary(Ui.t("ui.alchemy"), Nav.go.bind("alchemy", "")))
	else:
		sheet.act(Ui.primary(Ui.t("ui.to_map"), Nav.go.bind("adventure", "")))


static func use(id: String) -> void:
	var result: SimResult = Nav.send("use_pill", {"item_id": id})
	if not result.ok:
		return
	Feel.cue("pill")
	Feel.buzz("claim")
	if bool(result.data.get("injured", false)):
		Feel.toast(Ui.t("ui.pill_hurt"), "error")
	else:
		Feel.toast(Ui.t("ui.used", Look.item_name(id)), "good")


static func _ask_sell(id: String, worth: String) -> void:
	Nav.confirm(
		Look.item_name(id),
		Ui.t("ui.sell_ask", worth),
		Ui.t("ui.sell_short"),
		func() -> void:
			var result: SimResult = Nav.send("sell_item", {"item_id": id})
			if result.ok:
				Feel.cue("claim")
				Feel.toast(Ui.t("ui.sold", Kit.num(float(result.data["stones"]))), "loot")
	)
