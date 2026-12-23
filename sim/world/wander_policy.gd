class_name WanderPolicy
extends RefCounted

## Picks the next Wander node by authored priority and lifespan cost.


static func next_node(state: GameState, content: ContentDB) -> String:
	var best_id: String = ""
	var best_priority: int = -1
	for region_id: String in content.region_order:
		if not WorldMath.region_unlocked(state, content, region_id):
			continue
		var region: Dictionary = content.region(region_id)
		var nodes: Variant = region.get("nodes", [])
		if typeof(nodes) != TYPE_ARRAY:
			continue
		for node_raw: Variant in nodes:
			var node_id: String = str(node_raw)
			if WorldMath.block_key(state, content, node_id) != "":
				continue
			var node: Dictionary = WorldMath.node_record(content, node_id)
			var kind: String = str(node.get("kind", "hunt"))
			if kind == "event" or kind == "boss":
				continue
			var priority: int = int(content.world_float("priority_%s" % kind, 0.0))
			if priority > best_priority:
				best_priority = priority
				best_id = node_id
	return best_id
