class_name DaoConstellation
extends Control

## Pannable sky of ink dots joined by brush lines.

signal picked(node_id: String)

const DRAG_SLOP: float = 18.0
const HIT_RADIUS: float = 90.0
const LABEL_WIDTH: float = 230.0

var _pan: Vector2 = Vector2.ZERO
var _bounds: Vector2 = Vector2.ZERO
var _press: Vector2 = Vector2.ZERO
var _held: bool = false
var _dragged: bool = false
var _picked: String = ""


func _ready() -> void:
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_STOP
	custom_minimum_size = Vector2(0, 880)
	for node_id: String in Game.content.dao_nodes.keys():
		_bounds = _bounds.max(DaoInfo.position(Game.content, node_id) + Vector2(150, 150))


func show_pick(node_id: String) -> void:
	_picked = node_id
	queue_redraw()


func _gui_input(event: InputEvent) -> void:
	var click: InputEventMouseButton = event as InputEventMouseButton
	if click != null and click.button_index == MOUSE_BUTTON_LEFT:
		if click.pressed:
			_held = true
			_dragged = false
			_press = click.position
		elif _held:
			_held = false
			if not _dragged:
				_tap(click.position + _pan)
		accept_event()
	elif event is InputEventMouseMotion and _held:
		var motion: InputEventMouseMotion = event
		if _dragged or motion.position.distance_to(_press) > DRAG_SLOP:
			_dragged = true
			_pan = (_pan - motion.relative).clamp(Vector2.ZERO, (_bounds - size).max(Vector2.ZERO))
			queue_redraw()
		accept_event()


func _tap(at: Vector2) -> void:
	var best: String = ""
	var best_d: float = HIT_RADIUS
	for node_id: String in Game.content.dao_nodes.keys():
		var d: float = DaoInfo.position(Game.content, node_id).distance_to(at)
		if d < best_d:
			best_d = d
			best = node_id
	if best != "":
		picked.emit(best)


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(InkTheme.PAPER, 0.94))
	draw_set_transform(-_pan)
	var state: GameState = Game.sim.state
	var db: ContentDB = Game.content
	for node_id: String in db.dao_nodes.keys():
		var to: Vector2 = DaoInfo.position(db, node_id)
		var lit: bool = DaoInfo.status(state, db, node_id) == "owned"
		for need: String in DaoInfo.needs(db, node_id):
			var ink: Color = InkTheme.JADE if lit else Color(InkTheme.INK, 0.45)
			_stroke(DaoInfo.position(db, need), to, ink, 9.0 if lit else 6.0)
	for node_id: String in db.dao_nodes.keys():
		_star(node_id, DaoInfo.position(db, node_id), DaoInfo.status(state, db, node_id))
	draw_set_transform(Vector2.ZERO)
	draw_rect(Rect2(Vector2.ZERO, size), Color(InkTheme.INK, 0.4), false, 3.0)


## A slightly bowed stroke that swells in the middle.
func _stroke(from: Vector2, to: Vector2, ink: Color, width: float) -> void:
	var side: Vector2 = (to - from).orthogonal().normalized()
	var left: PackedVector2Array = []
	var right: PackedVector2Array = []
	for i: int in 13:
		var t: float = i / 12.0
		var swell: float = sin(t * PI)
		var mid: Vector2 = from.lerp(to, t) + side * swell * 10.0
		var half: float = width * (0.25 + 0.5 * swell)
		left.append(mid + side * half)
		right.append(mid - side * half)
	right.reverse()
	left.append_array(right)
	draw_colored_polygon(left, ink)


func _star(node_id: String, at: Vector2, status: String) -> void:
	if node_id == _picked:
		draw_arc(at, 46.0, 0.0, TAU, 40, InkTheme.CINNABAR, 6.0, true)
	match status:
		"owned":
			draw_circle(at, 32.0, InkTheme.JADE, true, -1.0, true)
			draw_circle(at + Vector2(-9, -9), 8.0, Color(InkTheme.PAPER, 0.5), true, -1.0, true)
		"open":
			draw_circle(at, 32.0, InkTheme.PAPER, true, -1.0, true)
			draw_arc(at, 30.0, 0.0, TAU, 40, InkTheme.INK, 6.0, true)
			draw_circle(at, 13.0, InkTheme.INK, true, -1.0, true)
		_:
			draw_circle(at, 24.0, InkTheme.PAPER, true, -1.0, true)
			draw_arc(at, 23.0, 0.0, TAU, 32, Color(InkTheme.INK_SOFT, 0.7), 3.0, true)
	var font: Font = InkTheme.ui_font()
	var px: int = Settings.font_size(32)
	var text: String = tr("dao.%s" % node_id)
	var box: Vector2 = font.get_multiline_string_size(
		text, HORIZONTAL_ALIGNMENT_CENTER, LABEL_WIDTH, px, 2
	)
	var base: Vector2 = at + Vector2(-LABEL_WIDTH / 2.0, 50.0)
	draw_rect(
		Rect2(at.x - box.x / 2.0 - 6.0, base.y, box.x + 12.0, box.y), Color(InkTheme.PAPER, 0.9)
	)
	draw_multiline_string(
		font,
		base + Vector2(0, font.get_ascent(px)),
		text,
		HORIZONTAL_ALIGNMENT_CENTER,
		LABEL_WIDTH,
		px,
		2,
		InkTheme.INK_SOFT if status == "sealed" else InkTheme.INK
	)
