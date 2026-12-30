class_name WanderPolicy
extends RefCounted

## Picks the next Wander node by authored priority and lifespan cost.


static func next_node(state: GameState, content: ContentDB) -> String:
	var best_id: String = ""
	var best_priority: int = -1
	var ranks: Dictionary = {}
	for region_id: String in content.region_order:
		if not WorldMath.region_unlocked(state, content, region_id):
			continue
		var region: Dictionary = content.region(region_id)
		var nodes: Variant = region.get("nodes", [])
		if typeof(nodes) != TYPE_ARRAY:
			continue
		for node_raw: Variant in nodes:
			var node_id: String = str(node_raw)
			var node: Dictionary = WorldMath.node_record(content, node_id)
			var kind: String = str(node.get("kind", "hunt"))
			if kind == "event" or kind == "boss":
				continue
			if not ranks.has(kind):
				ranks[kind] = int(content.world_float("priority_%s" % kind, 0.0))
			var priority: int = ranks[kind]
			# Only a node that would win is worth the full check.
			if priority <= best_priority or WorldMath.on_cooldown(state, node_id):
				continue
			if WorldMath.block_key(state, content, node_id) == "":
				best_priority = priority
				best_id = node_id
	return best_id
