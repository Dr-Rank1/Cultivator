class_name WorldValidator
extends RefCounted

## World, node, and event index checks.


func validate(db: ContentDB, i18n_keys: Dictionary) -> Array[String]:
	var errors: Array[String] = []
	_require_tuning(db, errors)
	if db.region_order.size() != 5:
		errors.append("expected 5 regions")
	for region_id: String in db.region_order:
		_validate_region(db, region_id, i18n_keys, errors)
	if db.event_order.size() != 66:
		errors.append("expected 66 events")
	for event_id: String in db.event_order:
		_validate_event(db, event_id, i18n_keys, errors)
	return errors


func _require_tuning(db: ContentDB, errors: Array[String]) -> void:
	var required: Array[String] = [
		"wander_interval_s",
		"wander_offline_loot_mult",
		"karma_min",
		"karma_max",
		"cooldown_hunt_s",
		"years_hunt",
		"priority_event",
	]
	for key: String in required:
		if not db.world_tuning.has(key):
			errors.append("world tuning missing %s" % key)


func _validate_region(
	db: ContentDB, region_id: String, i18n_keys: Dictionary, errors: Array[String]
) -> void:
	var region: Dictionary = db.region(region_id)
	var name_key: String = str(region.get("name_key", ""))
	if name_key.is_empty() or not i18n_keys.has(name_key):
		errors.append("region %s missing i18n %s" % [region_id, name_key])
	var unlock: String = str(region.get("unlock_realm", ""))
	if not db.has_realm(unlock):
		errors.append("region %s bad unlock realm" % region_id)
	var nodes: Variant = region.get("nodes", [])
	if typeof(nodes) != TYPE_ARRAY or (nodes as Array).size() != 8:
		errors.append("region %s needs 8 nodes" % region_id)
		return
	for node_raw: Variant in nodes:
		var node_id: String = str(node_raw)
		if not db.nodes.has(node_id):
			errors.append("region %s missing node %s" % [region_id, node_id])
			continue
		var node: Dictionary = db.nodes[node_id]
		var node_key: String = str(node.get("name_key", ""))
		if node_key.is_empty() or not i18n_keys.has(node_key):
			errors.append("node %s missing i18n %s" % [node_id, node_key])
		var enemy_id: String = str(node.get("enemy_id", ""))
		if enemy_id != "" and not db.enemies.has(enemy_id):
			errors.append("node %s bad enemy %s" % [node_id, enemy_id])


func _validate_event(
	db: ContentDB, event_id: String, i18n_keys: Dictionary, errors: Array[String]
) -> void:
	var event: Dictionary = db.events[event_id]
	var path: String = str(event.get("file", ""))
	errors.append_array(EventGraph.validate_file(path, i18n_keys))
	var region_id: String = str(event.get("region_id", ""))
	if not db.regions.has(region_id):
		errors.append("event %s bad region" % event_id)
	var origin: String = str(event.get("origin", ""))
	if origin != "" and not db.origins.has(origin):
		errors.append("event %s bad origin" % event_id)
