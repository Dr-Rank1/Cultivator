extends Page

var _realm: String = ""
var _foe: String = ""
var _head: VBoxContainer
var _rows: Dictionary = {}
var _go: FeelButton


func build() -> void:
	backdrop("sect_iron", 0.75)
	header(tr("ui.training"))
	_realm = st().realm_id
	_head = Kit.col()
	body.add_child(_head)
	scroller()


func signature() -> String:
	return _realm


func fill() -> void:
	_rows.clear()
	var chips: HFlowContainer = Kit.flow([], 8)
	for id: String in db().realms:
		chips.add_child(Kit.filter(Look.realm_name(id), id == _realm, _pick.bind(id)))
	list.add_child(chips)
	var foes: Array[String] = WorldInfo.sparring(db(), _realm)
	_go = Ui.primary("", _spar)
	foot.add_child(Kit.pad(_go, 60))
	for id: String in foes:
		var e: Dictionary = db().enemies[id]
		var kind: String = tr("ui.boss" if CombatInfo.is_boss(db(), id) else "ui.hunt")
		var note: String = "%s · %s" % [tr("element." + str(e.get("element", ""))), kind]
		var row: RewardRow = RewardRow.new(Look.foe(id), tr("enemy." + id), note)
		row.act(tr("ui.spar"), Nav.fight.bind(id))
		row.lead.mouse_filter = Control.MOUSE_FILTER_PASS
		(row.lead as FeelButton).acted.connect(_choose.bind(id))
		row.body.remove_child(row.text_box)
		var tap: FeelButton = Ui.tap(row.text_box, tr("enemy." + id), _choose.bind(id))
		tap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.body.add_child(tap)
		row.body.move_child(tap, 1)
		_rows[id] = row
		list.add_child(row)
	list.add_child(Ui.note(tr("ui.training_body"), true))
	Kit.clear(_head)
	if not foes.is_empty():
		_choose(foes[0] if not foes.has(_foe) else _foe, false)


func _choose(id: String, react: bool = true) -> void:
	_foe = id
	for other: String in _rows:
		(_rows[other] as RewardRow).picked(other == id)
	Kit.clear(_head)
	var e: Dictionary = db().enemies[id]
	var el: String = str(e.get("element", ""))
	var weak: String = CrestInfo.weakness(db(), id)
	var stats: Dictionary = CrestInfo.foe_stats(db(), id)
	var tags: Array = [Kit.chip(tr("element." + el), "el_" + el)]
	if CombatInfo.is_boss(db(), id):
		tags.append(Kit.chip(tr("ui.boss"), "boss", "Red"))
	if weak != "":
		tags.append(Kit.chip(Kit.tr_f("ui.weak_to", tr("element." + weak)), "el_" + weak, "Jade"))
	var lines: Array = [Kit.label(tr("enemy." + id), "LabelHeading"), Crest.chips(tags)]
	(
		lines
		. append(
			(
				Crest
				. chips(
					[
						Kit.chip("%s %s" % [tr("stat.hp"), Kit.num(stats["hp"])], "heart"),
						Kit.chip("%s %s" % [tr("stat.atk"), Kit.num(stats["atk"])], "attack"),
					]
				)
			)
		)
	)
	var blurb: String = "enemy.%s_blurb" % id
	if tr(blurb) != blurb and not Settings.large_text:
		lines.append(Kit.label(tr(blurb), "LabelCaption"))
	var art: Control = Crest.foe(id, Look.tune("crest_foe"))
	_head.add_child(Crest.side(Look.realm(_realm, "bg"), art, lines, 0.72))
	_go.say(Kit.tr_f("ui.spar_n", tr("enemy." + id)))
	if react:
		Feel.punch(art, 0.8, 0.35)


func _spar() -> void:
	Nav.fight(_foe)


func _pick(id: String) -> void:
	_realm = id
	refresh()
