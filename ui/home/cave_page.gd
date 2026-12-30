extends Page

var _field: Control
var _spots: Dictionary = {}
var _rings: Dictionary = {}
var _ranks: Dictionary = {}
var _queue: Label
var _queue_icon: TextureRect
var _bar: ProgressBarFancy


func build() -> void:
	backdrop("cave", 0.2)
	add_child(Ui.fade(Tokens.c("ink-night", 0.9), 0.7, 1.0))
	move_child(get_child(-1), 2)
	_ranks = st().cave_ranks.duplicate()
	_field = Ui.area()
	_field.resized.connect(_spread)
	body.add_child(_field)
	if not Feel.calm() and Tokens.budget("layers") > 0:
		for i: int in 2:
			var mist: TextureRect = Kit.picture(Kit.tex("mist"))
			mist.stretch_mode = TextureRect.STRETCH_SCALE
			mist.self_modulate = Tokens.c("text-light", 0.14)
			mist.offset_transform_enabled = true
			add_child(Kit.pin(mist, Vector2(0.5, 0.3 + 0.32 * i), Vector2(1600, 300)))
			move_child(mist, 2)
			Feel.loop(mist, "offset_transform_position:x", -180.0, 180.0, 18.0 + 6.0 * i)
	_queue = Kit.label("")
	_queue_icon = Kit.glyph("upgrade", 56, Tokens.c("gold"))
	_bar = Ui.bar("BarGold", 0.0)
	body.add_child(
		Kit.panel("PanelLacquer", Kit.row([_queue_icon, Kit.col([_queue, _bar], 8)], 24))
	)
	footer()


func signature() -> String:
	var s: GameState = st()
	return str(
		[
			s.cave_ranks,
			HallInfo.queued(s),
			HallInfo.plots(s),
			HallInfo.suggest(s, db()),
			ItemBag.count(s, "herbs") >= 1.0
		]
	)


func fill() -> void:
	var s: GameState = st()
	Kit.clear(_field)
	Kit.clear(foot)
	_spots.clear()
	_rings.clear()
	for id: String in db().cave_buildings:
		_spot(id)
		if CaveFlow.rank_of(s, id) > int(_ranks.get(id, 0)):
			_bounce.call_deferred(_spots[id], id)
	_spread()
	_ranks = s.cave_ranks.duplicate()
	var act: FeelButton
	var best: String = HallInfo.suggest(s, db())
	var empty: int = HallInfo.plots(s).find("empty")
	if Nav.dot("garden") > 0:
		act = Ui.primary(
			tr("ui.harvest_all"), Nav.claim.bind("harvest_all", {}, tr("ui.cave_harvest"), "")
		)
	elif best != "":
		var key: String = "ui.upgrade_n" if CaveFlow.rank_of(s, best) > 0 else "ui.build_n"
		act = Ui.primary(
			Kit.tr_f(key, Look.named(db().cave_buildings, best)), Nav.sheet.bind("building", best)
		)
	elif empty >= 0:
		act = Ui.primary(tr("ui.cave_plant"), Nav.send.bind("plant_plot", {"index": empty}))
	else:
		act = Ui.primary(tr("ui.alchemy"), Nav.go.bind("alchemy", ""))
	foot.add_child(Kit.pad(act, 80))


## Grows the buildings on tall screens, where the rows would otherwise drift apart.
func _spread() -> void:
	var k: float = clampf(_field.size.y / Look.tune("cave_field"), 1.0, Look.tune("cave_grow"))
	for id: String in _spots:
		var look: Array = Look.of("cave", id, [])
		var node: Control = _spots[id]
		var at: Vector2 = Vector2(lerpf(look[2], 0.5, (k - 1.0) * 0.4), look[3])
		Kit.pin(node, at, Vector2(380, 340) * k)
		for child: Control in node.get_children():
			var at_in: Vector2 = Vector2(child.anchor_left, child.anchor_top)
			if child is PanelContainer or child is RedDot or child.anchor_right != at_in.x:
				continue
			if not child.has_meta("box"):
				child.set_meta("box", Vector2(child.offset_right, child.offset_bottom) * 2.0)
			Kit.pin(child, at_in, (child.get_meta("box") as Vector2) * k)


func _spot(id: String) -> void:
	var look: Array = Look.of("cave", id, [])
	var rank: int = CaveFlow.rank_of(st(), id)
	var busy: bool = not HallInfo.job(st(), db(), id).is_empty()
	var title: String = Look.named(db().cave_buildings, id)
	var node: FeelButton = Kit.button("", Nav.sheet.bind("building", id), "ButtonBare")
	node.accessibility_name = title
	_field.add_child(Kit.pin(node, Vector2(look[2], look[3]), Vector2(380, 340)))
	_spots[id] = node
	var bare: bool = rank == 0 and not busy
	var art: TextureRect = Kit.picture(Kit.art("cave_plot" if bare else look[0]))
	var ground: TextureRect = Kit.picture(Kit.tex("glow"))
	ground.stretch_mode = TextureRect.STRETCH_SCALE
	ground.self_modulate = Tokens.c("ink-night")
	node.add_child(Kit.pin(ground, Vector2(0.5, 0.7), Vector2(520, 180)))
	if rank > 0:
		var glow: TextureRect = Kit.glow(Tokens.c("jade" if id == "spirit_array" else "gold", 0.4))
		node.add_child(Kit.fill(glow, -40))
		Ui.pulse(glow, 0.5, 1.0, 2.4)
	elif bare:
		var ghost: TextureRect = Kit.picture(Kit.art(look[0]))
		ghost.self_modulate = Tokens.c("text-muted", Look.tune("plot_ghost"))
		ghost.show_behind_parent = true
		art.add_child(Kit.fill(ghost))
		var plus: TextureRect = Kit.picture(Kit.tex("round_on"))
		plus.add_child(Kit.fill(Kit.glyph(look[1], 0, Tokens.c("gold")), 26))
		art.add_child(Kit.pin(plus, Vector2(0.44, 0.46), Vector2(104, 104)))
	else:
		art.self_modulate = Tokens.c("text-muted", 0.7)
	art.offset_transform_enabled = true
	node.add_child(Kit.pin(art, Vector2(0.5, 0.46), Vector2(400, 366)))
	if rank > 0 and not Feel.calm():
		_ambient(id, art)
	if busy:
		var ring: Ring = Ring.new(Tokens.c("gold"), 10)
		node.add_child(Kit.pin(ring, Vector2(0.5, 0.42), Vector2(310, 310)))
		_rings[id] = ring
	var text: String = "%s · %s" % [title, Kit.num(rank)] if rank > 0 else title
	var tag: PanelContainer = Ui.scrim(text, "LabelChipGold" if rank > 0 else "LabelChip")
	var extent: Vector2 = tag.get_combined_minimum_size().max(Vector2(0, 56))
	node.add_child(Kit.pin(tag, Vector2(0.5, 0.92), extent))
	if id == "herb_garden":
		node.set_dot(Nav.dot("garden"))


func _ambient(id: String, art: TextureRect) -> void:
	match id:
		"spirit_array":
			var runes: TextureRect = Kit.picture(Kit.tex("runes"))
			runes.self_modulate = Tokens.c("jade", 0.5)
			runes.show_behind_parent = true
			art.add_child(Kit.fill(runes, -20))
			Ui.spin(runes, 40.0)
		"herb_garden":
			for i: int in 3:
				var mote: TextureRect = Kit.glow(Tokens.c("jade"))
				art.add_child(Kit.pin(mote, Vector2(0.3 + 0.2 * i, 0.6), Vector2(60, 60)))
				_rise(mote, 90.0, 2.4 + 0.5 * i)
		"library":
			var lamp: TextureRect = Kit.glow(Tokens.c("gold", 0.6))
			art.add_child(Kit.pin(lamp, Vector2(0.5, 0.6), Vector2(160, 120)))
			Ui.pulse(lamp, 0.3, 1.0, 1.8)
		"alchemy_furnace", "forge":
			var smoke: TextureRect = Kit.picture(Kit.tex("mist"))
			smoke.self_modulate = Tokens.c("text-muted", 0.6)
			var x: float = 0.66 if id == "forge" else 0.5
			art.add_child(Kit.pin(smoke, Vector2(x, 0.14), Vector2(160, 120)))
			_rise(smoke, 120.0, 3.0)


func _rise(node: Control, by: float, time: float) -> void:
	node.offset_transform_enabled = true
	var loop: Tween = node.create_tween().set_loops()
	loop.tween_property(node, "offset_transform_position:y", -by, time).from(0.0)
	loop.parallel().tween_property(node, "modulate:a", 0.0, time).from(1.0)


func _bounce(node: Control, id: String) -> void:
	if not is_instance_valid(node):
		return
	Feel.cue("level_up")
	Feel.punch(node, 1.25, 0.6)
	Feel.burst(node.get_global_rect().get_center(), Tokens.c("gold"), 24)
	Feel.toast("%s: %s" % [tr("ui.cave_finished"), Look.named(db().cave_buildings, id)], "good")


func tick() -> void:
	for id: String in _rings:
		(_rings[id] as Ring).show_ratio(float(HallInfo.job(st(), db(), id).get("ratio", 1.0)))
	var queue: Array[String] = HallInfo.queued(st())
	_bar.visible = not queue.is_empty()
	if queue.is_empty():
		Ui.set_text(_queue, tr("ui.queue_idle"))
		_queue_icon.texture = Kit.icon("upgrade")
		return
	var job: Dictionary = HallInfo.job(st(), db(), queue[0])
	_queue_icon.texture = Kit.icon(str(Look.of("cave", queue[0], [])[1]))
	var text: String = (
		"%s · %s" % [Look.named(db().cave_buildings, queue[0]), Look.time(job["left"])]
	)
	if queue.size() > 1:
		text += "  " + Kit.tr_f("ui.queued_n", Kit.num(queue.size() - 1))
	Ui.set_text(_queue, text)
	_bar.show_ratio(job["ratio"])


func focus(target: String) -> void:
	if db().cave_buildings.has(target):
		Nav.sheet("building", target)
