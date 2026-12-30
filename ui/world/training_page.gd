extends Page

var _realm: String = ""


func build() -> void:
	backdrop("sect_iron", 0.75)
	header(tr("ui.training"))
	_realm = st().realm_id
	scroller()


func signature() -> String:
	return _realm


func fill() -> void:
	list.add_child(Ui.note(tr("ui.training_body"), true))
	var chips: HFlowContainer = Kit.flow([], 8)
	for id: String in db().realms:
		chips.add_child(Kit.filter(Look.realm_name(id), id == _realm, _pick.bind(id)))
	list.add_child(chips)
	var foes: Array[String] = WorldInfo.sparring(db(), _realm)
	for id: String in foes:
		var e: Dictionary = db().enemies[id]
		var kind: String = tr("ui.boss" if bool(e.get("boss", false)) else "ui.hunt")
		var note: String = "%s · %s" % [tr("element." + str(e.get("element", ""))), kind]
		var row: RewardRow = RewardRow.new(Look.foe(id), tr("enemy." + id), note)
		row.act(tr("ui.spar"), Nav.fight.bind(id))
		list.add_child(row)
	if not foes.is_empty():
		foot.add_child(
			Kit.pad(
				Ui.primary(Kit.tr_f("ui.spar_n", tr("enemy." + foes[0])), Nav.fight.bind(foes[0])),
				60
			)
		)


func _pick(id: String) -> void:
	_realm = id
	refresh()
