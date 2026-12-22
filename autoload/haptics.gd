extends Node

## Short haptic tick. Mobile only.


func tick() -> void:
	perfect()


func perfect() -> void:
	_buzz(30)


func hit() -> void:
	_buzz(24)


func parry() -> void:
	_buzz(55)


func thunder() -> void:
	_buzz(40)


func crescendo() -> void:
	_buzz(80)


func _buzz(ms: int) -> void:
	if Settings.haptics_off:
		return
	if OS.has_feature("mobile"):
		Input.vibrate_handheld(ms)
