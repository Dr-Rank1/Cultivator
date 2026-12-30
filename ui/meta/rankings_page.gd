extends Page

var _top: bool = false


func build() -> void:
	backdrop("azure_peaks", 0.8)
	header(tr("ui.rankings"))
	scroller()


func signature() -> String:
	return str([Rankings.power(st(), db()), _top])


func fill() -> void:
	var rows: Array[Dictionary] = Rankings.board(st(), db())
	var podium: HBoxContainer = Kit.row([], 12, true)
	for i: int in [1, 0, 2]:
		podium.add_child(_stand(rows[i], i))
	list.add_child(podium)
	(
		list
		. add_child(
			(
				Kit
				. flow(
					[
						Kit.filter(tr("ui.near_me"), not _top, _view.bind(false)),
						Kit.filter(tr("ui.the_summit"), _top, _view.bind(true)),
					]
				)
			)
		)
	)
	var span: int = int(Look.tune("rank_window"))
	var place: int = Rankings.rank(st(), db())
	var win: Vector2i = (
		Vector2i(3, 3 + span * 2) if _top else MetaInfo.window(place, rows.size(), span)
	)
	if not _top:
		win.x = maxi(win.x, place - 2)
	for i: int in range(win.x, win.y):
		list.add_child(_row(rows[i], i + 1))
	if _top and place > 3:
		foot.add_child(_row(rows[place - 1], place))
	foot.add_child(Kit.pad(Ui.primary(tr("ui.climb"), Nav.go.bind("cultivate", "")), 100))


func _view(top: bool) -> void:
	_top = top
	refresh()


func _stand(row: Dictionary, i: int) -> Control:
	var seal: SealStamp = Look.npc_seal(row, 112 if i == 0 else 88)
	var name_node: Label = Kit.label(Look.npc_name(row), "LabelChip", true)
	var card: PanelContainer = (
		Kit
		. panel(
			"RowCardOn" if row.get("player", false) else "PanelLacquer",
			(
				Kit
				. col(
					[
						Kit.label(Kit.num(i + 1), "LabelTitle" if i == 0 else "LabelHeading", true),
						name_node,
						Kit.label(Kit.num(row["power"]), "LabelChipGold", true),
					],
					4
				)
			)
		)
	)
	card.custom_minimum_size = Vector2(320, [250, 200, 160][i])
	var col: VBoxContainer = Kit.col([Ui.center(seal), card], 8)
	col.alignment = BoxContainer.ALIGNMENT_END
	col.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	return col


func _row(row: Dictionary, place: int) -> RewardRow:
	var num: Label = Kit.line(Kit.num(place), "LabelGold")
	num.custom_minimum_size.x = 72
	var mine: bool = row.get("player", false)
	var note: String = Look.realm_name(str(row["realm"]))
	if mine:
		note += " · " + tr("ui.you")
	elif row.get("rival", false):
		note += " · " + tr("ui.rival")
	var line: RewardRow = RewardRow.new(
		Kit.row([num, Look.npc_seal(row, 80)], 8), Look.npc_name(row), note
	)
	line.picked(mine)
	line.body.add_child(Kit.chip(Kit.num(row["power"]), "attack", "Gold" if mine else ""))
	return line
