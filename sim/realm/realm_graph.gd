class_name RealmGraph
extends RefCounted

## Seeded Secret Realm floor graph.


static func build(content: ContentDB, seed_value: int, tier: int) -> Dictionary:
	var rng: SimRng = SimRng.new(seed_value)
	var low: int = int(content.secret_tuning.get("floors_min", 8))
	var high: int = int(content.secret_tuning.get("floors_max", 12))
	var floors: int = rng.randi_range(low, high)
	var nodes: Array[Dictionary] = []
	var kinds: Array[String] = ["combat", "elite", "rest", "merchant", "event", "treasure"]
	var weights: Array[float] = [42.0, 10.0, 14.0, 10.0, 12.0, 12.0]
	var enemies: Array[String] = _enemies(content, false)
	var elites: Array[String] = _enemies(content, true)
	var bosses: Array[String] = boss_pool(content)
	for i: int in floors:
		var kind: String = "boss" if i == floors - 1 else kinds[rng.weighted_pick(weights)]
		if i == 2:
			kind = "rest"
		if i == floors - 3:
			kind = "elite"
		var enemy_id: String = ""
		if kind == "combat":
			enemy_id = enemies[rng.randi_range(0, enemies.size() - 1)]
		elif kind == "elite":
			enemy_id = elites[rng.randi_range(0, elites.size() - 1)]
		elif kind == "boss":
			enemy_id = bosses[rng.randi_range(0, bosses.size() - 1)]
		nodes.append({"kind": kind, "enemy_id": enemy_id, "done": false})
	return {
		"seed": seed_value,
		"tier": tier,
		"floors": floors,
		"index": 0,
		"phase": "map",
		"nodes": nodes,
		"relics": [],
		"offers": [],
		"marks": 0.0,
		"hp_ratio": 1.0,
		"cleared": false,
		"abandoned": false,
	}


static func fingerprint(run: Dictionary) -> String:
	var parts: Array[String] = []
	var nodes: Variant = run.get("nodes", [])
	if typeof(nodes) != TYPE_ARRAY:
		return ""
	for row_raw: Variant in nodes:
		if typeof(row_raw) != TYPE_DICTIONARY:
			continue
		var row: Dictionary = row_raw
		parts.append("%s:%s" % [str(row.get("kind", "")), str(row.get("enemy_id", ""))])
	return ",".join(PackedStringArray(parts))


static func boss_pool(content: ContentDB) -> Array[String]:
	var ids: Array[String] = []
	for raw: Variant in content.secret_tuning.get("bosses", []):
		ids.append(str(raw))
	return ids


static func _enemies(content: ContentDB, elite: bool) -> Array[String]:
	var ids: Array[String] = []
	var realms: Array = content.secret_tuning.get("elite_realms" if elite else "enemy_realms", [])
	for enemy_id: String in content.enemies.keys():
		var row: Dictionary = content.enemies[enemy_id]
		if not bool(row.get("boss", false)) and realms.has(str(row.get("realm_id", ""))):
			ids.append(enemy_id)
	if ids.is_empty():
		ids.append("dust_jackal")
	ids.sort()
	return ids
