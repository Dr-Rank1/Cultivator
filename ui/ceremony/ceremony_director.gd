class_name CeremonyDirector
extends Control

## Plays one ceremony at a time in five beats. A tap skips to the reward.

signal finished(kind: String)

const BEATS: Array[String] = ["anticipation", "impact", "reveal", "reward", "settle"]

static var main: CeremonyDirector

var current: CeremonyStage
var beat: String = ""
var held: bool = false
var _queue: Array[Dictionary] = []
var _left: float = 0.0
var _age: float = 0.0


func _ready() -> void:
	Kit.fill(self)
	z_index = 20
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	main = self


func _exit_tree() -> void:
	if main == self:
		main = null


func play(spec: Dictionary) -> void:
	if str(spec.get("kind", "")) == "rank":
		for waiting: Dictionary in _queue:
			if str(waiting.get("kind", "")) == "rank":
				spec["from"] = waiting.get("from", 0)
				waiting.merge(spec, true)
				return
	_queue.append(spec)
	_next()


## Puts a ceremony ahead of everything waiting.
func play_first(spec: Dictionary) -> void:
	_queue.push_front(spec)
	_next()


func busy() -> bool:
	return current != null


func hold(on: bool) -> void:
	held = on
	if not on:
		_next()


func clear() -> void:
	_queue.clear()
	if current != null:
		current.queue_free()
		current = null
		beat = ""


func _next() -> void:
	if current != null or held or _queue.is_empty():
		return
	current = CeremonyStage.new(_queue.pop_front())
	current.tapped.connect(skip)
	current.closed.connect(finish)
	add_child(current)
	_age = 0.0
	_enter("anticipation")


func _enter(next: String) -> void:
	beat = next
	_left = current.enter(next)


func _process(delta: float) -> void:
	if current == null:
		return
	var step: float = minf(delta / maxf(Engine.time_scale, 0.01), 0.25)
	_age += step
	if beat == "reward" and not current.auto_close():
		return
	_left -= step
	if _age > Look.tune("ceremony_cap") and beat != "reward" and beat != "settle":
		skip()
	elif _left <= 0.0:
		advance()


func advance() -> void:
	var at: int = BEATS.find(beat)
	if at < 0 or at >= BEATS.size() - 1:
		_end()
	else:
		_enter(BEATS[at + 1])


## Jumps to the reward. On a light ceremony a second tap closes it.
func skip() -> void:
	if current == null:
		return
	if beat == "reward":
		if current.auto_close():
			finish()
		return
	if beat == "settle":
		return
	current.skipped = true
	_enter("reward")


func finish() -> void:
	if current != null and beat != "settle":
		_enter("settle")


func _end() -> void:
	var spec: Dictionary = current.spec
	current.queue_free()
	current = null
	beat = ""
	if spec.has("done"):
		(spec["done"] as Callable).call()
	finished.emit(str(spec.get("kind", "")))
	_next()
