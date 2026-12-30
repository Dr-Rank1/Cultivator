extends RefCounted


static func open(kind: String, arg: String) -> LiveSheet:
	match kind:
		"node":
			return LiveSheet.open(
				Look.named(Nav.db().nodes, arg),
				kind,
				_node.bind(arg),
				func() -> String: return WorldMath.block_key(Nav.state(), Nav.db(), arg)
			)
		"regions":
			return LiveSheet.open(Ui.t("ui.regions"), kind, _regions)
	return LiveSheet.open(
		Ui.t("ui.puppet"),
		kind,
		_puppet,
		func() -> String: return str(SpiritPuppet.order(Nav.state()))
	)


static func _node(sheet: LiveSheet, id: String) -> void:
	var s: GameState = Nav.state()
	var db: ContentDB = Nav.db()
	var kind: String = str(db.nodes[id].get("kind", ""))
	var info: Dictionary = WorldDrops.preview(s, db, id)
	var foe: String = str(info["enemy"])
	var chips: HFlowContainer = (
		Kit
		. flow(
			[
				Kit.chip(Ui.t("kind." + kind), str(Look.of("nodes", kind)), "Gold"),
				Kit.chip("-" + Look.years(WorldMath.years_cost(db, kind)), "hourglass"),
			],
			8
		)
	)
	chips.alignment = FlowContainer.ALIGNMENT_BEGIN
	var lines: Array = [chips]
	var art: RarityFrame
	if foe != "":
		art = Look.foe(foe, 200)
		var el: String = str(db.enemies[foe].get("element", ""))
		lines.push_front(Kit.label(Ui.t("enemy." + foe), "LabelHeading"))
		chips.add_child(Kit.chip(Ui.t("element." + el), "el_" + el))
	else:
		art = Look.emblem(str(Look.of("nodes", kind)), "spirit", 200)
		lines.append(Ui.note(Ui.t("kind." + kind + "_body")))
	sheet.add(Look.hero(art, lines))
	var finds: Array[String] = WorldInfo.finds(s, db, id)
	if not finds.is_empty():
		sheet.add(Ui.heading(Ui.t("ui.may_find")))
		var grid: HFlowContainer = Kit.flow([], 12)
		grid.alignment = FlowContainer.ALIGNMENT_BEGIN
		for item: String in finds:
			var slot: RarityFrame = Look.slot(item, 0, 112)
			slot.acted.connect(func() -> void: Feel.toast(Look.item_name(item), "info"))
			grid.add_child(slot)
		sheet.add(grid)
	var teach: String = str(info["teach"])
	if teach != "":
		sheet.add(
			RewardRow.new(Look.badge(teach), Look.item_name(teach), Ui.t("ui.may_learn")).picked()
		)
	var block: String = WorldMath.block_key(s, db, id)
	if block != "":
		var why: PanelContainer = Kit.chip(Ui.t(block), "hourglass", "Red")
		sheet.add(why)
		if block == "ui.node_cooldown":
			sheet.on_tick = func() -> void:
				Ui.set_text(why, Ui.t("ui.rests_for", Look.time(WorldInfo.rest_left(s, id))))
	sheet.act(
		Ui.primary(Ui.t("ui.fight" if foe != "" else "ui.explore"), _explore.bind(id), Ui.t(block))
	)


static func _explore(id: String) -> void:
	Nav.close_all()
	var result: SimResult = Nav.send("explore_node", {"node_id": id})
	if result.ok:
		Nav.travel(result.data)


static func _regions(sheet: LiveSheet) -> void:
	var s: GameState = Nav.state()
	var db: ContentDB = Nav.db()
	for id: String in db.region_order:
		var pic: TextureRect = Kit.picture(Look.night(id), Vector2(112, 112))
		pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		var row: RewardRow = RewardRow.new(
			pic, Look.named(db.regions, id), Ui.t("ui.trips_n", Kit.num(WorldInfo.progress(s, id)))
		)
		if WorldMath.region_unlocked(s, db, id):
			row.act(Ui.t("ui.go"), Nav.go.bind("adventure", id))
		else:
			row.locked(Ui.t("ui.opens_at", Look.realm_name(WorldInfo.unlock_realm(db, id))))
		sheet.add(row)
	(
		sheet
		. add(
			(
				Kit
				. flow(
					[
						Kit.chip(
							"%s %s" % [Ui.t("ui.karma"), Kit.num(roundf(s.karma))], "seal_yinyang"
						),
						Kit.chip(
							"%s %s" % [Ui.t("ui.dao_heart"), Kit.num(roundf(s.dao_heart))], "heart"
						),
					]
				)
			)
		)
	)
	sheet.act(Ui.primary(Ui.t("ui.continue"), Nav.close))


static func _puppet(sheet: LiveSheet) -> void:
	var now: Dictionary = SpiritPuppet.order(Nav.state())
	sheet.add(Ui.note(Ui.t("ui.puppet_hint")))
	var orders: Array = []
	for o: String in SpiritPuppet.ORDERS:
		orders.append([o, Ui.t("puppet." + o), str(Look.of("nodes", o))])
	_group(sheet, "ui.puppet_order", "order", orders, now["order"])
	var places: Array = []
	for id: String in SpiritPuppet.regions(Nav.state(), Nav.db()):
		places.append([id, Look.named(Nav.db().regions, id), ""])
	_group(sheet, "ui.puppet_region", "region", places, now["region"])
	var keeps: Array = []
	for y: Variant in SpiritPuppet.reserves(Nav.db()):
		keeps.append([float(y), Ui.t("ui.puppet_years", Kit.num(float(y))), ""])
	_group(sheet, "ui.puppet_reserve", "reserve", keeps, now["reserve"])
	sheet.act(Ui.primary(Ui.t("ui.continue"), Nav.close))


static func _group(sheet: LiveSheet, title: String, key: String, rows: Array, now: Variant) -> void:
	sheet.add(Ui.heading(Ui.t(title)))
	var box: HFlowContainer = Kit.flow([], 8)
	box.alignment = FlowContainer.ALIGNMENT_BEGIN
	for row: Array in rows:
		box.add_child(
			Kit.filter(row[1], row[0] == now, Nav.send.bind("set_puppet", {key: row[0]}), row[2])
		)
	sheet.add(box)
