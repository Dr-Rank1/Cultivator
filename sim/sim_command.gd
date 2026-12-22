class_name SimCommand
extends RefCounted

## UI intent sent down into the sim.

var kind: String = ""
var payload: Dictionary = {}


func _init(command_kind: String = "", command_payload: Dictionary = {}) -> void:
	kind = command_kind
	payload = command_payload
