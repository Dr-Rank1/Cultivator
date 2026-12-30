extends RefCounted

static var _element: String = ""


static func open(kind: String, uid: String) -> LiveSheet:
	var inst: Dictionary = ArtifactFlow.find(Nav.state(), uid)
	var def: Dictionary = Nav.db().artifacts.get(str(inst.get("def_id", "")), {})
	_element = str(def.get("element", "wood"))
	var fill: Callable = (_forge if kind == "forge" else _fill).bind(uid)
	return LiveSheet.open(
		Ui.t(str(def.get("name_key", ""))),
		kind,
		fill,
		func() -> String:
			var s: GameState = Nav.state()
			return str([ArtifactFlow.find(s, uid), s.equipped, _element, int(s.stones)])
	)


static func _head(sheet: LiveSheet, inst: Dictionary) -> void:
	var def: Dictionary = Nav.db().artifacts[str(inst["def_id"])]
	var art: RarityFrame = Look.gear(inst, 200)
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var chips: HFlowContainer = (
		Kit
		. flow(
			[
				Kit.chip(Ui.t("rarity." + str(inst["rarity"])), "", "Gold"),
				Kit.chip(Ui.t("ui.slot_" + str(def["slot"]))),
				ElementGlyph.new(str(def.get("element", "wood"))),
			],
			8
		)
	)
	chips.alignment = FlowContainer.ALIGNMENT_BEGIN
	Crest.notice(sheet, "tier", chips.get_child(0), str(inst["rarity"]))
	var lines: Array = [chips]
	var stats: Dictionary = GearAdvice.stats(Nav.db(), inst)
	for stat: String in stats:
		var value: float = stats[stat]
		var shown: Label = Kit.label("")
		Crest.count(
			sheet,
			"stat_" + stat,
			shown,
			Look.stat_number(stat, value),
			Look.stat_shape(stat, value)
		)
		(
			lines
			. append(
				(
					Kit
					. row(
						[
							Kit.glyph(str(Look.of("stats", stat, "sparkle")), 36, Tokens.c("gold")),
							shown,
						],
						8
					)
				)
			)
		)
	sheet.add(Look.hero(art, lines))


static func _fill(sheet: LiveSheet, uid: String) -> void:
	var s: GameState = Nav.state()
	var db: ContentDB = Nav.db()
	var inst: Dictionary = ArtifactFlow.find(s, uid)
	if inst.is_empty():
		sheet.close.call_deferred()
		return
	_head(sheet, inst)
	var slot: String = GearAdvice.slot_of(db, inst)
	var worn: bool = str(s.equipped.get(slot, "")) == uid
	if worn:
		sheet.add(Kit.chip(Ui.t("ui.equipped"), "check", "Jade"))
	else:
		var delta: Dictionary = GearAdvice.delta(s, db, inst)
		var chips: HFlowContainer = Kit.flow([], 8)
		for stat: String in delta:
			var change: float = delta[stat]
			chips.add_child(
				Kit.delta(Look.stat_text(stat, change), BagInfo.better(db, stat, change))
			)
		if not delta.is_empty():
			sheet.add(Ui.note(Ui.t("ui.compare"), true))
			sheet.add(chips)
	var forge: Callable = Nav.sheet.bind("forge", uid)
	(
		sheet
		. act(
			(
				Kit
				. row(
					[
						Ui.button(Ui.t("ui.dismantle"), _ask_break.bind(uid), "dismantle"),
						(
							Ui.button(Ui.t("ui.unequip"), _off.bind(slot), "down")
							if worn
							else Ui.button(Ui.t("ui.forge"), forge, "forge")
						),
					]
				)
			)
		)
	)
	if worn:
		sheet.act(Ui.primary(Ui.t("ui.forge"), forge))
	else:
		sheet.act(Ui.primary(Ui.t("ui.equip"), _on.bind(uid)))


static func _on(uid: String) -> void:
	Nav.close_all()
	if Nav.send("equip_artifact", {"uid": uid}).ok:
		Feel.cue("claim")
		Feel.buzz("claim")


static func _off(slot: String) -> void:
	Nav.close_all()
	Nav.send("unequip_artifact", {"slot": slot})


static func _ask_break(uid: String) -> void:
	Nav.confirm(
		Ui.t("ui.dismantle"),
		Ui.t("ui.dismantle_ask"),
		Ui.t("ui.dismantle"),
		func() -> void: Nav.send("dismantle_artifact", {"uid": uid})
	)


static func _forge(sheet: LiveSheet, uid: String) -> void:
	var s: GameState = Nav.state()
	var db: ContentDB = Nav.db()
	var inst: Dictionary = ArtifactFlow.find(s, uid)
	if inst.is_empty():
		sheet.close.call_deferred()
		return
	_head(sheet, inst)
	var def: Dictionary = db.artifacts[str(inst["def_id"])]
	var inlays: Array = inst.get("inlays", [])
	sheet.add(Ui.heading(Ui.t("ui.refine")))
	if inlays.is_empty():
		sheet.add(Ui.note(Ui.t("ui.no_inlays")))
	else:
		var held: HBoxContainer = Kit.row([], 12, true)
		for i: int in inlays.size():
			var el: String = str(inlays[i])
			var socket: Control = (
				Kit.glyph("ring", 56, Tokens.c("text-muted", 0.5))
				if el == ""
				else ElementGlyph.new(el, 64)
			)
			Crest.notice(sheet, "inlay_%d" % i, socket, el)
			held.add_child(socket)
		sheet.add(held)
		var bonus: String = JourneyText.pct(db.item_float("inlay_elem_bonus", 0.08))
		sheet.add(
			Ui.note(Ui.t("ui.inlay_hint", [Ui.t("element." + str(def["element"])), bonus]), true)
		)
		var picks: HFlowContainer = Kit.flow([], 8)
		for el: String in CombatMath.ELEMENTS:
			picks.add_child(
				Kit.filter(Ui.t("element." + el), el == _element, _choose.bind(el), "el_" + el)
			)
		sheet.add(picks)
		var cost: float = CaveFlow.refine_cost(s)
		var refine: FeelButton = Ui.button(
			Ui.t("ui.refine_with", Ui.t("element." + _element)), _refine.bind(uid), "refine"
		)
		refine.block(Ui.t(BagInfo.refine_block(s, inst, _element)))
		var price: String = (
			Ui.t("ui.free") if cost <= 0.0 else "1 " + Look.item_name("refine_stone")
		)
		sheet.add(Kit.chip(price, "refine"))
		sheet.add(refine)
	var up: Dictionary = {"stones": BagInfo.upgrade_cost(db), "spirit_ore": 1}
	sheet.act(Ui.note(Ui.t("ui.upgrade_hint"), true))
	sheet.act(Look.rewards(up, 96))
	sheet.act(
		Ui.primary(Ui.t("ui.upgrade"), _upgrade.bind(uid), Ui.t(BagInfo.upgrade_block(s, db, inst)))
	)


static func _choose(el: String) -> void:
	_element = el
	LiveSheet.refresh_all()


static func _refine(uid: String) -> void:
	var inst: Dictionary = ArtifactFlow.find(Nav.state(), uid)
	var index: int = ArtifactFlow.free_inlay(inst, _element)
	if Nav.send("refine_artifact", {"uid": uid, "index": index, "element": _element}).ok:
		Feel.cue("claim")


static func _upgrade(uid: String) -> void:
	var inst: Dictionary = ArtifactFlow.find(Nav.state(), uid)
	var result: SimResult = Nav.send("upgrade_artifact", {"uid": uid})
	if result.ok:
		(
			Nav
			. celebrate(
				{
					"kind": "loot",
					"title": Ui.t("ui.upgraded"),
					"items": {str(inst["def_id"]): 1},
					"tier": str(result.data["rarity"]),
				}
			)
		)
