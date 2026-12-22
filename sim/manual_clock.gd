class_name ManualClock
extends SimClock

## Test clock. Call advance() to move both unix and monotonic time.

var _unix: float = 0.0
var _mono: float = 0.0


func _init(start_unix: float = 1_700_000_000.0) -> void:
	_unix = start_unix
	_mono = 0.0


func unix_seconds() -> float:
	return _unix


func monotonic_seconds() -> float:
	return _mono


func advance(seconds: float) -> void:
	_unix += seconds
	_mono += seconds


func set_unix(unix_value: float) -> void:
	_unix = unix_value
