extends Page

var cat: String = ""


func build() -> void:
	backdrop("sunken_jade", 0.8)
	header(tr("ui.codex"))
	var cats: Array = Codex.categories(db())
	cat = arg if cats.has(arg) else str(cats[0])
	if not cats.has(arg):
		for c: String in cats:
			if MetaInfo.codex_ready(st(), db(), c) > 0:
				cat = c
				break
	scroller()


func signature() -> String:
	return str([cat, Codex.count(st(), db(), cat), Nav.dot("codex")])


func fill() -> void:
	var s: GameState = st()
	var have: int = Codex.count(s, db(), cat)
	var total: int = Codex.entries(db(), cat).size()
	var marks: HBoxContainer = Kit.row([], 8, true)
	for step: Variant in Codex.steps(db()):
		var n: int = int(step)
		var status: String = Codex.status(s, db(), cat, n, have)
		var label: String = Kit.tr_f("ui.pct", Kit.num(n))
		var mark: FeelButton = Kit.button(
			label,
			_mark.bind(n, status),
			"ChipButtonOn" if status == "ready" else "ChipButton",
			"check" if status == "claimed" else ("gift" if status == "ready" else "lock")
		)
		mark.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		mark.set_dot(1 if status == "ready" else 0)
		Crest.notice(self, "%s_%d" % [cat, n], mark, status)
		marks.add_child(mark)
	(
		list
		. add_child(
			(
				Kit
				. panel(
					"PanelLacquer",
					(
						Kit
						. col(
							[
								Crest.stat(
									Crest.memory(),
									"codex_" + cat,
									"codex",
									tr("codex." + cat),
									have,
									Crest.pattern("ui.mandate_progress", Kit.num(total))
								),
								Crest.bar(
									Crest.memory(),
									"codex_bar_" + cat,
									"BarGold",
									float(have) / maxf(total, 1.0)
								),
								marks,
							],
							12
						)
					)
				)
			)
		)
	)
	var chips: HFlowContainer = Kit.flow([], 8)
	for c: String in Codex.categories(db()):
		var chip: FeelButton = Kit.filter(tr("codex." + c), c == cat, focus.bind(c))
		chip.set_dot(1 if MetaInfo.codex_ready(s, db(), c) > 0 else 0)
		chips.add_child(chip)
	list.add_child(chips)
	var grid: GridContainer = Kit.grid(int(Look.tune("codex_cols")))
	for id: String in MetaInfo.codex_order(s, db(), cat):
		var found: bool = Codex.found(s, cat, id)
		var node: RarityFrame = CodexLook.slot(cat, id, found, 176)
		node.mouse_filter = Control.MOUSE_FILTER_PASS
		if found:
			node.acted.connect(Nav.sheet.bind("entry", cat + ":" + id))
		else:
			node.block(tr("codex.hint_" + cat))
		grid.add_child(node)
	list.add_child(grid)
	var ready_step: int = MetaInfo.codex_ready(s, db(), cat)
	var act: FeelButton
	if Nav.dot("codex") > 1:
		act = Ui.primary(
			tr("ui.claim_all"), Nav.claim.bind("claim_all", {"id": "codex"}, tr("ui.codex"), "")
		)
	elif ready_step > 0:
		act = Ui.primary(tr("ui.claim"), _mark.bind(ready_step, "ready"))
	else:
		act = Ui.primary(tr("ui.to_map"), Nav.go.bind("adventure", ""))
	foot.add_child(Kit.pad(act, 100))


func focus(target: String) -> void:
	if Codex.categories(db()).has(target):
		cat = target
		refresh()
		(list.get_parent().get_parent() as ScrollContainer).scroll_vertical = 0


func _mark(step: int, status: String) -> void:
	if status == "ready":
		Nav.claim("codex_claim", {"id": cat, "step": step}, tr("ui.codex"))
		return
	var parts: PackedStringArray = []
	var items: Dictionary = Codex.reward(db(), step)
	for id: String in items:
		parts.append("%s %s" % [Look.item_name(id), Kit.num(items[id])])
	Feel.toast(" · ".join(parts), "info")
