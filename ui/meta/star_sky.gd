class_name StarSky
extends Control

## Pannable constellation of Dao stars.

signal picked(id: String)

const SIDE: float = 128.0
const SLOP: float = 20.0

var pick: String = ""
var _sky: Control
var _stars: Dictionary = {}
var _glows: Dictionary = {}
var _bounds: Vector2 = Vector2.ZERO
var _time: float = 0.0
var _held: bool = false
var _moved: float = 0.0
var _speed: Vector2 = Vector2.ZERO
var _next: String = ""


func _init() -> void:
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_STOP
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	_sky = Control.new()
	_sky.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_sky.draw.connect(_paths)
	add_child(_sky)
	for id: String in Game.content.dao_nodes:
		var at: Vector2 = spot(id)
		_bounds = _bounds.max(at + Vector2(160, 160))
		var glow: TextureRect = Kit.glow(Tokens.c("gold", 0.7))
		glow.position = at - Vector2(150, 150)
		glow.size = Vector2(300, 300)
		_sky.add_child(glow)
		_glows[id] = glow
		var star: FeelButton = FeelButton.round_icon(
			icon(id), tr("dao." + id), _tap.bind(id), SIDE, false
		)
		star.position = at - Vector2.ONE * SIDE * 0.5
		star.size = Vector2.ONE * SIDE
		_sky.add_child(star)
		_stars[id] = star
	_sky.size = _bounds


static func icon(id: String) -> String:
	return str(Look.of("dao", MetaInfo.star_stat(Game.content, id), "dao"))


static func spot(id: String) -> Vector2:
	return DaoInfo.position(Game.content, id) * Look.tune("sky_scale") + Vector2(0, 40)


func refresh(chosen: String) -> void:
	pick = chosen
	var s: GameState = Game.sim.state
	_next = MetaInfo.suggest(s, Game.content) if pick == "" else ""
	for id: String in _stars:
		var star: FeelButton = _stars[id]
		var status: String = DaoInfo.status(s, Game.content, id)
		var afford: bool = DaoTree.can_buy(s, Game.content, id) == ""
		var lit: bool = status == "owned" or id == pick or id == _next
		star.select(lit)
		star.face.modulate.a = 0.6 if status == "sealed" and id != pick else 1.0
		var tone: String = "gold" if lit else ("jade" if afford else "text-muted")
		star.mark.self_modulate = Tokens.c(tone)
		(_glows[id] as Control).visible = lit
	_sky.queue_redraw()


func center_on(id: String) -> void:
	_pan(size * Vector2(0.5, 0.35) - spot(id) - _sky.position)


func burst(id: String) -> void:
	var star: Control = _stars[id]
	Feel.punch(star, 1.5, 0.5)
	Feel.burst(star.get_global_rect().get_center(), Tokens.c("gold"), 32)


func _pan(by: Vector2) -> void:
	var slack: Vector2 = Vector2(size.x * 0.25, 0)
	var low: Vector2 = (size - _bounds).min(Vector2.ZERO) - slack
	_sky.position = (_sky.position + by).clamp(low, slack)


func _tap(id: String) -> void:
	if _moved <= SLOP:
		picked.emit(id)


func _input(event: InputEvent) -> void:
	if SheetHost.main != null and SheetHost.main.is_open():
		_held = false
		return
	var click: InputEventMouseButton = event as InputEventMouseButton
	if click != null and click.button_index == MOUSE_BUTTON_LEFT:
		if click.pressed:
			_held = get_global_rect().has_point(click.position) and is_visible_in_tree()
			_moved = 0.0
			_speed = Vector2.ZERO
		else:
			_held = false
	elif _held and event is InputEventMouseMotion:
		var by: Vector2 = (event as InputEventMouseMotion).relative
		_moved += by.length()
		if _moved > SLOP:
			_pan(by)
			_speed = by * 40.0


func _process(delta: float) -> void:
	if Feel.calm():
		return
	_time += delta
	if not _held and _speed.length() > 20.0:
		_pan(_speed * delta)
		_speed *= exp(-Look.tune("kinetic") * delta)
	_sky.queue_redraw()


func _paths() -> void:
	var s: GameState = Game.sim.state
	var db: ContentDB = Game.content
	for id: String in db.dao_nodes:
		var status: String = DaoInfo.status(s, db, id)
		var to: Vector2 = spot(id)
		for need: String in DaoInfo.needs(db, id):
			var from: Vector2 = spot(need)
			if status == "owned":
				_sky.draw_line(from, to, Tokens.c("gold", 0.25), 20.0, true)
				_sky.draw_line(from, to, Tokens.c("gold"), 6.0, true)
				var k: float = fposmod(_time * 0.6 + to.x * 0.01, 1.0)
				_sky.draw_circle(from.lerp(to, k), 10.0, Tokens.c("text-light", sin(k * PI)))
			elif status == "open":
				_sky.draw_dashed_line(from, to, Tokens.c("jade", 0.9), 6.0, 16.0)
			else:
				_sky.draw_dashed_line(from, to, Tokens.c("text-muted", 0.4), 4.0, 16.0)
		if id == pick or id == _next:
			_sky.draw_arc(
				to,
				SIDE * 0.5 + 14 + sin(_time * 3.0) * 4.0,
				0,
				TAU,
				48,
				Tokens.c("gold"),
				5.0,
				true
			)
