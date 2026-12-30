class_name KineticScroll
extends ScrollContainer

## Scroll container with eased wheel steps and momentum after a mouse drag.
## Touch drags keep Godot's own inertia.

const EASE: float = 12.0
const FRICTION: float = 6.0
const STEP: float = 160.0

var _goal: float = 0.0
var _at: float = 0.0
var _speed: float = 0.0
var _drag: bool = false
var _moved: float = 0.0


func _ready() -> void:
	set_process(false)


## Fades the lower edge while more content waits below.
func soften() -> void:
	var edge: TextureRect = TextureRect.new()
	edge.texture = Kit.tex("fade")
	edge.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	edge.stretch_mode = TextureRect.STRETCH_SCALE
	edge.self_modulate = Tokens.c("ink-night", 0.9)
	edge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var holder: Node2D = Node2D.new()
	holder.z_index = 1
	holder.add_child(edge)
	add_child(holder)
	var bar: VScrollBar = get_v_scroll_bar()
	var follow: Callable = func() -> void:
		edge.visible = bar.value < bar.max_value - bar.page - 8.0
		edge.position = Vector2(0, size.y - 64.0)
		edge.size = Vector2(size.x, 64.0)
	bar.changed.connect(follow)
	bar.value_changed.connect(func(_v: float) -> void: follow.call())
	resized.connect(follow)


func glide(to: float) -> void:
	_at = scroll_vertical
	_goal = _clamp(to)
	_speed = 0.0
	if Settings.reduced_motion:
		scroll_vertical = int(_goal)
	else:
		set_process(true)


func _clamp(v: float) -> float:
	var bar: VScrollBar = get_v_scroll_bar()
	return clampf(v, 0.0, maxf(bar.max_value - bar.page, 0.0))


func _input(event: InputEvent) -> void:
	if not is_visible_in_tree() or DisplayServer.is_touchscreen_available():
		return
	var mouse: InputEventMouseButton = event as InputEventMouseButton
	if mouse != null:
		_button(mouse)
	elif _drag and event is InputEventMouseMotion:
		var dy: float = (event as InputEventMouseMotion).relative.y
		_moved += absf(dy)
		if _moved > scroll_deadzone:
			if _moved - absf(dy) <= scroll_deadzone:
				propagate_notification(NOTIFICATION_SCROLL_BEGIN)
			_at = _clamp(_at - dy)
			scroll_vertical = int(_at)
			_speed = lerpf(_speed, -dy * 60.0, 0.4)


func _button(mouse: InputEventMouseButton) -> void:
	var inside: bool = get_global_rect().has_point(mouse.position)
	var wheel: int = 0
	if mouse.button_index == MOUSE_BUTTON_WHEEL_DOWN:
		wheel = 1
	elif mouse.button_index == MOUSE_BUTTON_WHEEL_UP:
		wheel = -1
	if wheel != 0 and inside and mouse.pressed and _topmost():
		glide((_goal if is_processing() else float(scroll_vertical)) + wheel * STEP)
		get_viewport().set_input_as_handled()
	elif mouse.button_index == MOUSE_BUTTON_LEFT:
		if mouse.pressed and inside and _topmost():
			_drag = true
			_moved = 0.0
			_speed = 0.0
			_at = scroll_vertical
			set_process(false)
		elif _drag and not mouse.pressed:
			_drag = false
			if _moved > scroll_deadzone:
				propagate_notification.call_deferred(NOTIFICATION_SCROLL_END)
				set_process(not Settings.reduced_motion)


func _topmost() -> bool:
	var host: SheetHost = SheetHost.main
	if host == null or not host.is_open():
		return true
	return host.body() != null and is_ancestor_of(host.body())


func _process(delta: float) -> void:
	if absf(_speed) > 20.0:
		_at = _clamp(_at + _speed * delta)
		_speed *= exp(-FRICTION * delta)
		_goal = _at
	else:
		_speed = 0.0
		_at = lerpf(_at, _goal, 1.0 - exp(-EASE * delta))
		if absf(_at - _goal) < 1.0:
			_at = _goal
			set_process(false)
	scroll_vertical = int(_at)
