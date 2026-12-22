class_name EventLog
extends RefCounted

## Append-only log of typed sim events for the current step.

var _events: Array[SimEvent] = []


func push(event: SimEvent) -> void:
	_events.append(event)


func drain() -> Array[SimEvent]:
	var out: Array[SimEvent] = _events.duplicate()
	_events.clear()
	return out


func size() -> int:
	return _events.size()
