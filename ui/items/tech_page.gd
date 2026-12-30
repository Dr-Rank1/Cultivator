extends Page

var _order: Array[String] = []
var _show_locked: bool = false


func build() -> void:
	backdrop("sect_azure", 0.8)
	var auto: FeelButton = Kit.button(
		tr("ui.auto"), Nav.send.bind("auto_loadout", {}), "ChipButton", "auto"
	)
	header(tr("ui.techniques"), auto)
	_order = Loadout.active(st(), db()).duplicate()
	scroller()


func signature() -> String:
	return str([Loadout.active(st(), db()), st().known_techniques.size(), _show_locked])


func fill() -> void:
	var active: Array[String] = Loadout.active(st(), db())
	var known: Array[String] = Loadout.known(st(), db())
	var cap: int = Loadout.slots(st(), db())
	var slots: HFlowContainer = Kit.flow([], 12)
	for i: int in cap:
		if i < active.size():
			var node: RarityFrame = Look.slot(active[i], 0, 112)
			node.acted.connect(_toggle.bind(active[i]))
			slots.add_child(node)
		else:
			var blank: RarityFrame = Look.empty_slot("techniques", 112)
			blank.mouse_filter = Control.MOUSE_FILTER_IGNORE
			slots.add_child(blank)
	var count: String = Kit.tr_f("ui.loadout_slots", [Kit.num(active.size()), Kit.num(cap)])
	list.add_child(
		Kit.panel(
			"PanelLacquer",
			Kit.col(
				[
					Kit.label(count, "LabelGold", true),
					slots,
					Kit.label(tr("ui.resonance_hint"), "LabelCaption", true)
				]
			)
		)
	)
	(
		list
		. add_child(
			(
				Kit
				. flow(
					[
						Kit.filter(tr("ui.learned"), not _show_locked, _tab.bind(false)),
						Kit.filter(tr("ui.loadout_unlearned"), _show_locked, _tab.bind(true)),
					]
				)
			)
		)
	)
	if _show_locked:
		for id: String in db().techniques:
			if not known.has(id):
				list.add_child(
					RewardRow.new(Look.badge(id), Look.item_name(id)).locked(JourneyText.source(id))
				)
	else:
		for id: String in known:
			if not _order.has(id):
				_order.append(id)
		for id: String in _order:
			var on: bool = active.has(id)
			var row: RewardRow = RewardRow.new(
				Look.badge(id), Look.item_name(id), JourneyText.technique(id)
			)
			row.picked(on).act(
				tr("ui.remove" if on else "ui.carry"),
				_toggle.bind(id),
				"ButtonSelected" if on else "ButtonSecondary"
			)
			list.add_child(row)
	foot.add_child(Kit.pad(Ui.primary(tr("ui.training"), Nav.go.bind("training", "")), 100))


func _tab(locked: bool) -> void:
	_show_locked = locked
	refresh()


func _toggle(id: String) -> void:
	Nav.send("toggle_technique", {"technique_id": id})
