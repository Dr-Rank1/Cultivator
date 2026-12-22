class_name DialogueHost
extends Node

## Hosts Dialogue Manager without a seventh autoload and sandboxes mutations.

var manager: Node
var api: EventAPI


func _ready() -> void:
	manager = load("res://addons/dialogue_manager/dialogue_manager.gd").new()
	manager.name = "DialogueManager"
	add_child(manager)
	manager.set("include_singletons", false)
	manager.set("include_classes", false)
	manager.set("include_dialogue_resource_as_self", false)
	manager.set("validate_member_access", _allow_event_api)


func bind(game_state: GameState, content: ContentDB) -> EventAPI:
	api = EventAPI.new(game_state, content)
	return api


func next_line(resource: Resource, key: String) -> Variant:
	return await manager.call("get_next_dialogue_line", resource, key, [api])


func _allow_event_api(thing: Variant, member: StringName, _kind: StringName) -> String:
	if thing is EventAPI and EventAPI.METHODS.has(str(member)):
		return ""
	return "event mutation blocked"
