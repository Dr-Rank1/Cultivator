extends Page

const FILTERS: Array[String] = ["all", "gear", "use", "herb", "mat"]

var _filter: String = "all"
var _by_name: bool = false
var _worn: HBoxContainer
var _chips: HFlowContainer


func build() -> void:
	backdrop("cave", 0.8)
	var links: HBoxContainer = (
		Kit
		. row(
			[
				FeelButton.round_icon(
					"furnace", tr("ui.alchemy"), Nav.go.bind("alchemy", ""), 96, false
				),
				FeelButton.round_icon("sort", tr("ui.sort_name"), _sort, 96, false),
			],
			8
		)
	)
	(links.get_child(0) as FeelButton).block(Nav.lock("alchemy"), true)
	header(tr("ui.bag"), links)
	_worn = Kit.row([], 24, true)
	body.add_child(_worn)
	_chips = Kit.flow([], 8)
	body.add_child(_chips)
	scroller()


func signature() -> String:
	var s: GameState = st()
	return str([s.inventory, s.owned_artifacts, s.equipped, s.bag_capacity, _filter, _by_name])


func fill() -> void:
	var s: GameState = st()
	Kit.clear(_worn)
	for slot: String in BagInfo.SLOTS:
		var uid: String = str(s.equipped.get(slot, ""))
		var node: RarityFrame
		if uid == "":
			node = Look.empty_slot(slot, 150)
			node.accessibility_name = tr("ui.slot_" + slot)
			node.acted.connect(_pick.bind("gear"))
		else:
			node = Look.gear(ArtifactFlow.find(s, uid), 150)
			node.acted.connect(Nav.sheet.bind("gear", uid))
		_worn.add_child(Kit.col([node, Kit.line(tr("ui.slot_" + slot), "LabelCaption")], 4))
	Kit.clear(_chips)
	for id: String in FILTERS:
		_chips.add_child(Kit.filter(tr("ui.filter_" + id), id == _filter, _pick.bind(id)))
	var grid: GridContainer = Kit.grid(5, 24)
	var hints: Array[String] = GearAdvice.suggestions(s, db())
	if _filter in ["all", "gear"]:
		for inst: Dictionary in BagInfo.spare_gear(s, db()):
			var uid: String = str(inst["uid"])
			var node: RarityFrame = Look.gear(inst, 176)
			node.set_hint(hints.has(uid))
			node.acted.connect(Nav.sheet.bind("gear", uid))
			grid.add_child(node)
	if _filter != "gear":
		for id: String in _sorted(BagInfo.items(s, db(), _filter)):
			var node: RarityFrame = Look.slot(id, ItemBag.count(s, id), 176)
			Crest.slot_count(self, id, node, ItemBag.count(s, id))
			node.acted.connect(Nav.sheet.bind("item", id))
			grid.add_child(node)
	if grid.get_child_count() == 0:
		grid.free()
		var text: String = tr("ui.no_artifacts" if _filter == "gear" else "ui.bag_empty")
		list.add_child(Ui.empty("bag", text, tr("ui.to_map"), Nav.go.bind("adventure", "")))
	else:
		list.add_child(Kit.pad(grid, 0, 16))
	var used: String = Kit.tr_f(
		"ui.bag_slots", [Kit.num(ItemBag.slots_used(s)), Kit.num(s.bag_capacity)]
	)
	var full: bool = BagInfo.is_full(s)
	var cost: String = Kit.num(BagInfo.expand_cost(db()))
	var grow: FeelButton = Kit.button(
		Kit.tr_f("ui.bag_expand", cost), Nav.send.bind("upgrade_bag", {}), "ChipButton", "stones"
	)
	var room: PanelContainer = Kit.chip(used, "bag", "Red" if full else "")
	var shape: String = Crest.pattern("ui.bag_slots", Kit.num(ItemBag.slots_used(s)), true)
	Crest.count(self, "room", Ui.text_of(room), s.bag_capacity, shape)
	foot.add_child(Kit.row([room, grow], 16, true))
	if not hints.is_empty():
		foot.add_child(Kit.pad(Ui.primary(tr("ui.equip_best"), _best), 100))
	else:
		foot.add_child(Kit.pad(Ui.primary(tr("ui.to_map"), Nav.go.bind("adventure", "")), 100))


func _sorted(ids: Array[String]) -> Array[String]:
	ids.sort_custom(
		func(a: String, b: String) -> bool:
			if not _by_name and Look.tier(a) != Look.tier(b):
				return Tokens.tier_rank(Look.tier(a)) > Tokens.tier_rank(Look.tier(b))
			return Look.item_name(a) < Look.item_name(b)
	)
	return ids


func focus(target: String) -> void:
	if not ArtifactFlow.find(st(), target).is_empty():
		Nav.sheet("gear", target)


func _pick(id: String) -> void:
	_filter = id
	refresh()


func _sort() -> void:
	_by_name = not _by_name
	Feel.toast(tr("ui.sort_name" if _by_name else "ui.sort_rarity"))
	refresh()


func _best() -> void:
	if Nav.send("equip_best").ok:
		Feel.success(_worn)
