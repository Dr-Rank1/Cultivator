extends Page

var _name: LineEdit
var _begin: FeelButton


func build() -> void:
	backdrop("misty_woods", 0.55)
	body.add_child(Kit.label(tr("ui.new_life"), "LabelTitle", true))
	scroller()
	_name = Kit.field(tr("ui.name"))
	_name.max_length = int(db().tuning_float("name_max_chars", 16.0))
	_name.alignment = HORIZONTAL_ALIGNMENT_CENTER
	_name.text = st().cultivator_name
	_name.text_changed.connect(func(_t: String) -> void: _check())
	_begin = Ui.primary(tr("ui.begin"), _on_begin)
	body.move_child(foot, -1)
	var holder: VBoxContainer = Kit.col([_name, _begin])
	body.add_child(Kit.pad(holder, 0, 0, 32))


func signature() -> String:
	return str([st().root_tier, st().root_weights, st().rerolls_left, st().pending_origin])


func fill() -> void:
	var s: GameState = st()
	if not s.last_life.is_empty():
		var last: Dictionary = s.last_life
		var note: String = (
			"%s · %s"
			% [
				Look.realm_name(str(last.get("realm_id", ""))),
				Look.years(float(last.get("age_years", 0.0)))
			]
		)
		var row: RewardRow = RewardRow.of(
			"rebirth", "%s: %s" % [tr("ui.last_life"), str(last.get("name", ""))], note
		)
		row.reward("dao", "+" + Kit.num(float(last.get("insight_gain", 0.0))), "Gold")
		list.add_child(row)
	var roots: HBoxContainer = Kit.row([], 8, true)
	for i: int in CombatMath.ELEMENTS.size():
		var cell: VBoxContainer = (
			Kit
			. col(
				[
					ElementGlyph.new(CombatMath.ELEMENTS[i], 96),
					Kit.line(Kit.num(s.root_weights[i]), "LabelBody"),
					Kit.line(tr("element." + CombatMath.ELEMENTS[i]), "LabelCaption"),
				],
				4
			)
		)
		roots.add_child(cell)
	var reroll: FeelButton = Ui.button(
		Kit.tr_f("ui.reroll_n", Kit.num(s.rerolls_left)), _reroll, "auto"
	)
	if s.rerolls_left <= 0:
		reroll.block(tr("error.no_rerolls"))
	var tier: Label = Kit.label(
		Kit.tr_f("ui.root_n", tr("tier." + s.root_tier)), "LabelTitle", true
	)
	var panel: PanelContainer = Kit.panel("PanelLacquer", Kit.col([tier, roots, reroll], 24))
	list.add_child(panel)
	Feel.pop_in(panel)
	list.add_child(Ui.heading(tr("ui.origin")))
	for id: String in db().origins:
		var row: RewardRow = RewardRow.of(
			str(Look.of("origins", id, "seal_peak")), tr("origin." + id), tr("origin.%s_blurb" % id)
		)
		if not LifeInfo.origin_open(s, id):
			row.locked(tr("ui.origin_hint"))
		elif s.pending_origin == id:
			row.picked()
			row.body.add_child(SealStamp.new("check", "red", 72))
		else:
			row.act(tr("ui.choose"), _choose.bind(id))
		list.add_child(row)
	_check()


func _check() -> void:
	if _begin == null:
		return
	var why: String = ""
	if st().pending_origin == "":
		why = tr("error.need_origin")
	elif _name.text.strip_edges() == "":
		why = tr("error.need_name")
	_begin.block(why)


func _reroll() -> void:
	if Nav.send("reroll_root").ok:
		refresh()


func _choose(id: String) -> void:
	Nav.send("choose_origin", {"origin_id": id})
	refresh()


func _on_begin() -> void:
	if Nav.send("set_name", {"name": _name.text}).ok and Nav.send("begin_life").ok:
		Nav.call_shell("enter")


func back() -> void:
	Nav.call_shell("show_overlay", "shell/title_page")
