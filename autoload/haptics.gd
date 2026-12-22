extends Node

## Short haptic tick. Mobile only.


func tick() -> void:
	perfect()


func perfect() -> void:
	if OS.has_feature("mobile"):
		Input.vibrate_handheld(30)
