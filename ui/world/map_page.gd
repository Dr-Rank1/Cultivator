extends Page

static var _last: String = ""

var region: String = ""
var pick: String = ""
var _title: Label
var _count: Label
var _bar: ProgressBarFancy
var _field: Control
var _route: RouteLayer
var _nodes: Dictionary = {}
var _rings: Dictionary = {}
var _glow: TextureRect
var _go: FeelButton
var _wander: FeelButton
var _art: TextureRect


func build() -> void:
	region = WorldInfo.region_of(db(), arg)
	if region == "":
		region = _last if _last != "" else WorldInfo.newest(st(), db())
	_art = backdrop(region, 0.35)
	add_child(Ui.fade(Tokens.c("ink-night", 0.95), 0.6, 1.0))
	move_child(get_child(-1), 2)
	_title = Kit.label("", "LabelHeading")
	_count = Kit.label("", "LabelCaption")
	_bar = Ui.bar("BarGold", 0.0, 20)
	var info: FeelButton = Ui.tap(
		Kit.col([_title, _count, _bar], 4), tr("ui.regions"), Nav.sheet.bind("regions", "")
	)
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	(
		body
		. add_child(
			(
				Kit
				. panel(
					"PanelLacquer",
					(
						Kit
						. row(
							[
								FeelButton.round_icon(
									"prev", tr("ui.prev"), _step.bind(-1), 96, false
								),
								info,
								FeelButton.round_icon(
									"next", tr("ui.next"), _step.bind(1), 96, false
								),
							]
						)
					)
				)
			)
		)
	)
	_field = Ui.area()
	_field.custom_minimum_size.y = Look.tune("route_min")
	_field.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var scroller: ScrollContainer = Kit.scroll(_field)
	body.add_child(scroller)
	_go = Ui.primary(tr("ui.explore"), _explore)
	body.add_child(Kit.pad(_go, 100, 8, 8))
	_wander = FeelButton.round_icon("wander", tr("ui.wander"), Nav.sheet.bind("wander", ""))
	var realm: FeelButton = FeelButton.round_icon(
		"realm", tr("ui.secret_realm"), Nav.go.bind("realm", "")
	)
	realm.block(Nav.lock("realm"), true)
	var puppet: FeelButton = FeelButton.round_icon(
		"puppet", tr("ui.puppet"), Nav.sheet.bind("puppet", "")
	)
	puppet.block(Nav.lock("puppet"), true)
	(
		body
		. add_child(
			(
				Ui
				. shortcuts(
					[
						_wander,
						FeelButton.round_icon(
							"techniques", tr("ui.techniques"), Nav.go.bind("techniques", "")
						),
						realm,
						puppet,
					]
				)
			)
		)
	)
	show_region(region)


func show_region(id: String) -> void:
	region = id
	_last = id
	pick = ""
	_art.texture = Look.night(id)
	Audio.play_ambient(id)
	Kit.clear(_field)
	_nodes.clear()
	_rings.clear()
	_route = RouteLayer.new()
	_field.add_child(_route)
	_glow = Kit.glow(Tokens.c("gold", 0.9))
	_field.add_child(_glow)
	Ui.pulse(_glow, 0.5, 1.0)
	var route: Array = Look.data()["route"]
	var ids: Array[String] = WorldInfo.nodes(db(), id)
	for i: int in ids.size():
		var spot: Array = route[i % route.size()]
		var at: Vector2 = Vector2(spot[0], spot[1])
		_route.points.append(at)
		_add_node(ids[i], at)
	_route.reveal(WorldInfo.lit(st(), db(), id))
	rebuild()
	_center.call_deferred()


func _add_node(id: String, at: Vector2) -> void:
	var kind: String = str(db().nodes[id].get("kind", ""))
	var side: float = 136.0 if kind == "boss" else 112.0
	var title: String = Look.named(db().nodes, id)
	var node: FeelButton = FeelButton.round_icon(
		str(Look.of("nodes", kind)), title, _open.bind(id), side
	)
	if kind == "boss":
		node.mark.self_modulate = Tokens.c("cinnabar-text")
	var extent: Vector2 = node.custom_minimum_size
	_field.add_child(Kit.pin(node, at, extent, Vector2(0, (extent.y - side) * 0.5)))
	var ring: Ring = Ring.new(Tokens.c("azure-text"), 8)
	ring.track = false
	node.face.add_child(Kit.fill(ring, -10))
	_nodes[id] = node
	_rings[id] = ring


func _center() -> void:
	var scroller: KineticScroll = _field.get_parent()
	var i: int = WorldInfo.nodes(db(), region).find(pick)
	var y: float = _route.points[i].y if i >= 0 else 1.0
	scroller.scroll_vertical = int(y * _field.size.y - scroller.size.y * 0.5)


func signature() -> String:
	var parts: Array = [region, pick, WorldInfo.progress(st(), region), st().wander_on]
	for id: String in _nodes:
		parts.append(WorldMath.block_key(st(), db(), id))
	return str(parts)


func fill() -> void:
	var open: bool = WorldMath.region_unlocked(st(), db(), region)
	var ids: Array[String] = WorldInfo.nodes(db(), region)
	if pick == "" or WorldMath.block_key(st(), db(), pick) != "":
		pick = WorldInfo.suggest(st(), db(), region)
	Ui.set_text(_title, Look.named(db().regions, region))
	var why: String = Kit.tr_f("ui.opens_at", Look.realm_name(WorldInfo.unlock_realm(db(), region)))
	var done: int = WorldInfo.progress(st(), region)
	Ui.set_text(_count, Kit.tr_f("ui.trips_n", Kit.num(done)) if open else why)
	_route.lit = WorldInfo.lit(st(), db(), region)
	_route.queue_redraw()
	_bar.show_ratio(_route.lit)
	_wander.select(st().wander_on)
	_glow.visible = pick != ""
	for i: int in ids.size():
		var node: FeelButton = _nodes[ids[i]]
		var block: String = WorldMath.block_key(st(), db(), ids[i])
		node.select(ids[i] == pick)
		node.modulate.a = 1.0 if block == "" else 0.6
		if ids[i] == pick:
			Kit.pin(_glow, _route.points[i], Vector2(300, 300))
	if not open:
		_go.say(tr("ui.explore"))
		_go.block(why)
	elif pick == "":
		_go.say(tr("ui.explore"))
		_go.block(tr("ui.node_cooldown"))
	else:
		_go.say(Kit.tr_f("ui.explore_n", Look.named(db().nodes, pick)))
		_go.block("")


func tick() -> void:
	for id: String in _rings:
		(_rings[id] as Ring).show_ratio(WorldInfo.rest_ratio(st(), db(), id))


func focus(target: String) -> void:
	var id: String = WorldInfo.region_of(db(), target)
	if id == "":
		return
	if id != region:
		show_region(id)
	if _nodes.has(target):
		pick = target
		rebuild()
		_center.call_deferred()
		Nav.sheet("node", target)


func _step(by: int) -> void:
	var order: Array[String] = db().region_order
	show_region(order[posmod(order.find(region) + by, order.size())])


func _open(id: String) -> void:
	pick = id
	refresh()
	Nav.sheet("node", id)


func _explore() -> void:
	Nav.sheet("node", pick)
