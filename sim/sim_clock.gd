class_name SimClock
extends RefCounted

## Injected time source. Sim code never reads OS or Time directly.


func unix_seconds() -> float:
	return 0.0


func monotonic_seconds() -> float:
	return 0.0
