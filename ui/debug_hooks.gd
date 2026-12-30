class_name DebugHooks
extends RefCounted

## The only shipped link to the debug tools. Release exports leave that folder out.

const HOOKS_PATH: String = "res://debug/debug_hooks.gd"


static func available(debug_build: bool = OS.is_debug_build(), path: String = HOOKS_PATH) -> bool:
	return debug_build and ResourceLoader.exists(path)


static func attach(kind: String, host: Node, target: Node) -> void:
	if not available():
		return
	var hooks: GDScript = load(HOOKS_PATH)
	hooks.call("attach", kind, host, target)
