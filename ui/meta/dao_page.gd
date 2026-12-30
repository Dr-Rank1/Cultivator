extends Page

var sky: StarSky
var pick: String = ""
var _purse: Label
var _links: Dictionary = {}


static func effect_text(id: String) -> String:
	var lines: PackedStringArray = []
	for effect: Dictionary in DaoInfo.effects(Game.content, id):
		var shown: String = LocaleText.active().number(float(effect["value"]))
		if effect.has("arg_key"):
			shown = Ui.t(str(effect["arg_key"]))
		var line: String = Ui.t(str(effect["key"]))
		lines.append(line % shown if line.contains("%s") else line)
	return "\n".join(lines)


func build() -> void:
	var stars: TextureRect = backdrop("stars", 0.2)
	if not Feel.calm():
		stars.offset_transform_enabled = true
		stars.offset_transform_scale = Vector2(1.1, 1.1)
		Feel.loop(stars, "offset_transform_position:x", -30.0, 30.0, 20.0)
	var purse: PanelContainer = Kit.chip("0", "dao", "Gold")
	_purse = Ui.text_of(purse)
	var top: HBoxContainer = Kit.row(
		[Kit.line(tr("ui.dao_insight"), "LabelGold"), purse, Kit.spacer()], 16
	)
	var reset: FeelButton = FeelButton.round_icon("auto", tr("ui.dao_respec"), _respec, 96, false)
	_links["respec"] = reset
	var heavens: FeelButton = FeelButton.round_icon(
		"heavens", tr("ui.heavens"), Nav.sheet.bind("heavens", ""), 96, false
	)
	top.add_child(heavens)
	top.add_child(reset)
	body.add_child(top)
	sky = StarSky.new()
	sky.picked.connect(choose)
	body.add_child(sky)
	var row: Array = []
	for link: Array in [
		["mandates", "mandate", "ui.mandates_short", ""],
		["achievements", "achievement", "ui.feats", ""],
		["codex", "codex", "ui.codex", ""],
		["rankings", "ranking", "ui.ranks_short", ""],
		["rebirth", "rebirth", "ui.rebirth_short", ""],
	]:
		var id: String = link[0]
		var go: Callable = Nav.go.bind(id, "") if Nav.PAGES.has(id) else Nav.sheet.bind(id, "")
		var node: FeelButton = FeelButton.round_icon(link[1], tr(link[2]), go, 104)
		node.block(Nav.lock(id), true)
		_links[id] = node
		row.append(node)
	body.add_child(Ui.shortcuts(row))
	footer()
	var first: String = MetaInfo.suggest(st(), db())
	if first != "":
		_aim.call_deferred(first)


func _aim(id: String) -> void:
	if not is_inside_tree():
		return
	await get_tree().process_frame
	sky.center_on(id)


func choose(id: String) -> void:
	pick = id
	refresh()


func signature() -> String:
	return str([pick, st().dao_insight, st().dao_nodes.size()])


func fill() -> void:
	Kit.clear(foot)
	sky.refresh(pick)
	Ui.count(_purse, floorf(st().dao_insight))
	(_links["respec"] as Control).visible = not st().dao_nodes.is_empty()
	if pick == "":
		var hint: Label = Ui.note(tr("ui.dao_pick_hint"), true)
		var first: String = MetaInfo.suggest(st(), db())
		var act: FeelButton
		if first == "":
			act = Ui.primary(tr("ui.mandates"), Nav.sheet.bind("mandates", ""))
		else:
			act = Ui.primary(tr("ui.find_star"), _find.bind(first))
		foot.add_child(Kit.panel("PanelLacquer", Kit.col([hint, Kit.pad(act, 48, 0, 8)])))
		return
	var block: String = DaoTree.can_buy(st(), db(), pick)
	var info: VBoxContainer = Kit.col(
		[Kit.label(tr("dao." + pick), "LabelGold"), Kit.label(effect_text(pick), "LabelChip")], 4
	)
	var chip: Control
	if block == "error.dao_owned":
		chip = Kit.chip(tr("ui.dao_owned"), "check", "Jade")
	else:
		chip = Kit.chip(
			Kit.num(MetaInfo.star_cost(db(), pick)),
			"dao",
			"Red" if block == "error.dao_insight" else "Gold"
		)
	var more: FeelButton = Ui.tap(
		Kit.row([Kit.glyph(StarSky.icon(pick), 64, Tokens.c("gold")), info, chip]),
		tr("dao." + pick),
		Nav.sheet.bind("star", pick)
	)
	var act2: FeelButton = Ui.primary(tr("ui.dao_buy"), _buy, Ui.t(block))
	if block != "":
		act2.on_denied = Nav.sheet.bind("star", pick)
	foot.add_child(Kit.panel("PanelLacquer", Kit.col([more, act2], 12)))


func tick() -> void:
	(_links["mandates"] as FeelButton).set_dot(Nav.dot("mandates") + Nav.dot("chest"))
	(_links["codex"] as FeelButton).set_dot(Nav.dot("codex"))


func _find(id: String) -> void:
	sky.center_on(id)
	choose(id)


func _buy() -> void:
	if Nav.send("dao_buy", {"node_id": pick}).ok:
		Feel.cue("level_up")
		Feel.buzz("claim")
		sky.burst(pick)


func _respec() -> void:
	Nav.confirm(
		tr("ui.dao_respec"),
		tr("ui.respec_ask"),
		tr("ui.dao_respec"),
		Nav.send.bind("dao_respec", {})
	)
