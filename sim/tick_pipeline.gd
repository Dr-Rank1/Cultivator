class_name TickPipeline
extends RefCounted

## Fixed 10 Hz accumulator with a maximum catch-up per frame.

var tick_hz: float = 10.0
var max_catch_up_ticks: int = 5
var _accumulator: float = 0.0


func _init(hz: float = 10.0, max_catch_up: int = 5) -> void:
	tick_hz = hz
	max_catch_up_ticks = max_catch_up


func tick_dt() -> float:
	return 1.0 / tick_hz


func consume(frame_dt: float) -> int:
	_accumulator += frame_dt
	var dt: float = tick_dt()
	var ticks: int = 0
	while _accumulator >= dt and ticks < max_catch_up_ticks:
		_accumulator -= dt
		ticks += 1
	if ticks >= max_catch_up_ticks:
		_accumulator = minf(_accumulator, dt)
	return ticks
