extends Page

var _pick: String = ""
var _ring: Ring
var _status: Label
var _tox: VBoxContainer
var _fire: TextureRect


func build() -> void:
	backdrop("cave", 0.7)
	header(tr("ui.alchemy"))
	_pick = BagInfo.recipe_for(db(), arg) if not db().recipes.has(arg) else arg
	var stage: Control = Ui.area(300)
	stage.custom_minimum_size.x = 300
	stage.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var mid: Vector2 = Vector2(0.5, 0.5)
	_fire = Kit.glow(Tokens.element("fire", 0.6))
	stage.add_child(Kit.pin(_fire, mid, Vector2(420, 420)))
	Ui.pulse(_fire, 0.5, 1.0, 1.2)
	_ring = Ring.new(Tokens.c("gold"), 12)
	stage.add_child(Kit.pin(_ring, mid, Vector2(290, 290)))
	stage.add_child(Kit.pin(Kit.picture(Kit.art("furnace")), mid, Vector2(220, 230)))
	_status = Kit.label("", "LabelHeading")
	_tox = Kit.col()
	body.add_child(Kit.panel("PanelLacquer", Look.hero(stage, [_status, _tox])))
	scroller()


func signature() -> String:
	var s: GameState = st()
	return str([s.inventory, s.furnace_recipe, s.furnace_recipe_b, _pick, int(s.toxicity)])


func fill() -> void:
	var s: GameState = st()
	Kit.clear(_tox)
	_tox.add_child(Look.toxicity(s.toxicity, -1.0, self))
	var order: Array[String] = BagInfo.recipes(s, db())
	if _pick == "" and not order.is_empty():
		_pick = order[0]
	if order.has(_pick):
		order.erase(_pick)
		order.push_front(_pick)
	rows(order, _row)
	var block: String = BagInfo.brew_block(s, db(), _pick)
	var title: String = Kit.tr_f("ui.brew_n", Look.named(db().recipes, _pick))
	var source: String = ""
	if block == "ui.need_herbs":
		source = NextGoal.source_of(s, db(), BagInfo.missing(s, db(), _pick))
	if source != "":
		var want: String = Look.item_name(BagInfo.missing(s, db(), _pick))
		foot.add_child(
			Kit.pad(Ui.primary(Kit.tr_f("ui.find_n", want), Nav.go.bind("adventure", source)), 60)
		)
	else:
		foot.add_child(Kit.pad(Ui.primary(title, _brew.bind(_pick), Ui.t(block)), 60))


func _row(id: String) -> RewardRow:
	var recipe: Dictionary = db().recipes[id]
	var out: String = str(recipe.get("output", ""))
	var lead: RarityFrame = Look.slot(out, 0, 112)
	lead.acted.connect(_choose.bind(id))
	var row: RewardRow = RewardRow.new(
		lead, Look.named(db().recipes, id), JourneyText.item_use(out)
	)
	var cost: Dictionary = recipe.get("cost", {})
	var chips: HFlowContainer = Kit.flow([], 8)
	chips.alignment = FlowContainer.ALIGNMENT_BEGIN
	for item: String in cost:
		var have: float = floorf(ItemBag.count(st(), item))
		var need: float = float(cost[item])
		var text: String = "%s %s/%s" % [Look.item_name(item), Kit.num(have), Kit.num(need)]
		chips.add_child(Kit.chip(text, Look.icon(item), "Jade" if have >= need else "Red"))
	row.text_box.add_child(chips)
	row.picked(id == _pick)
	if id != _pick:
		row.act(tr("ui.choose"), _choose.bind(id))
	else:
		row.body.add_child(SealStamp.new("check", "red", 64))
	return row


func tick() -> void:
	var jobs: Array[Dictionary] = BagInfo.brews(st(), db())
	_fire.visible = not jobs.is_empty()
	if jobs.is_empty():
		_ring.show_ratio(0.0)
		Ui.set_text(_status, tr("ui.furnace_idle"))
		return
	_ring.show_ratio(float(jobs[0]["ratio"]))
	var parts: PackedStringArray = []
	for job: Dictionary in jobs:
		parts.append(
			(
				"%s · %s · %s"
				% [
					Look.named(db().recipes, job["id"]),
					tr("quality." + str(job["quality"])),
					Look.time(job["left"])
				]
			)
		)
	Ui.set_text(_status, "\n".join(parts))


func _choose(id: String) -> void:
	_pick = id
	refresh()
	(list.get_parent().get_parent() as ScrollContainer).scroll_vertical = 0


func _brew(id: String) -> void:
	if Nav.send("brew", {"recipe_id": id}).ok:
		Audio.play_ui("furnace")
		Feel.punch(_ring, 1.1)
