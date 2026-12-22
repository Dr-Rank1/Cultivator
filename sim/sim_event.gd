class_name SimEvent
extends RefCounted

## Typed sim event. UI subscribes through EventLog / EventBus.

var kind: String = ""
var payload: Dictionary = {}


func _init(event_kind: String = "", event_payload: Dictionary = {}) -> void:
	kind = event_kind
	payload = event_payload
