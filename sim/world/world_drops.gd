class_name WorldDrops
extends RefCounted

## Enemy rotation on map nodes and the bonus drops from data/drops.json.


static func pool(content: ContentDB, node_id: String) -> Array[String]:
	var node: Dictionary = content.nodes.get(node_id, {})
	var ids: Array[String] = []
	for raw: Variant in node.get("pool", []):
		ids.append(str(raw))
	var first: String = str(node.get("enemy_id", ""))
	if ids.is_empty() and first != "":
		ids.append(first)
	return ids


## Each win on a node moves to the next enemy in its pool.
static func next_enemy(state: GameState, content: ContentDB, node_id: String) -> String:
	var ids: Array[String] = pool(content, node_id)
	if ids.is_empty():
		return ""
	var wins: Dictionary = JourneyPersist.part(state, "wins")
	return ids[int(wins.get(node_id, 0)) % ids.size()]


static func after_fight(
	state: GameState, content: ContentDB, rng: SimRng, node_id: String, enemy_id: String, auto: bool
) -> Array[Dictionary]:
	var found: Array[Dictionary] = []
	var node: Dictionary = content.nodes.get(node_id, {})
	var wins: Dictionary = JourneyPersist.part(state, "wins")
	wins[node_id] = int(wins.get(node_id, 0)) + 1
	var boss: bool = str(node.get("kind", "")) == "boss"
	var table: Dictionary = content.drops.get("enemies", {})
	var row: Dictionary = table.get(enemy_id, {})
	var rolls: int = 1 + Consumables.take_seek(state)
	for _i: int in rolls:
		for key: String in ["mat", "extra"]:
			var item_id: String = str(row.get(key, ""))
			if item_id != "" and (boss or _chance(content, rng, "drop_mat_chance", auto)):
				_give(state, content, item_id, found)
	var teach: String = str(row.get("teach", ""))
	if teach != "" and Loadout.learn(state, content, teach):
		found.append({"kind": "technique", "id": teach})
	var key_name: String = "drop_artifact_boss" if boss else "drop_artifact_hunt"
	if _chance(content, rng, key_name, auto):
		_artifact(state, content, rng, str(node.get("region_id", "")), found)
	return found


static func after_node(
	state: GameState, content: ContentDB, rng: SimRng, node_id: String, auto: bool
) -> Array[Dictionary]:
	var found: Array[Dictionary] = []
	var node: Dictionary = content.nodes.get(node_id, {})
	var region_id: String = str(node.get("region_id", ""))
	var treasure: bool = str(node.get("kind", "")) == "treasure"
	var list: Array = region(content, region_id).get("cache" if treasure else "gather", [])
	var key_name: String = "drop_cache_chance" if treasure else "drop_gather_chance"
	var rolls: int = 1 + Consumables.take_seek(state)
	for _i: int in rolls:
		if not list.is_empty() and _chance(content, rng, key_name, auto):
			_give(state, content, str(list[rng.randi_range(0, list.size() - 1)]), found)
	if treasure and _chance(content, rng, "drop_artifact_cache", auto):
		_artifact(state, content, rng, region_id, found)
	return found


static func region(content: ContentDB, region_id: String) -> Dictionary:
	var table: Dictionary = content.drops.get("regions", {})
	return table.get(region_id, {})


## Rare materials and a manual fragment for a cleared Secret Realm.
static func after_secret(state: GameState, content: ContentDB, tier: int, seed_value: int) -> Array:
	var found: Array[Dictionary] = []
	var rng: SimRng = SimRng.new(seed_value + tier)
	var table: Dictionary = content.drops.get("secret", {})
	var list: Array = table.get("materials", [])
	for _i: int in tier:
		if not list.is_empty():
			_give(state, content, str(list[rng.randi_range(0, list.size() - 1)]), found)
	var owned: Array[String] = Loadout.known(state, content)
	var order: int = content.realm_order(state.realm_id)
	var open: Array[String] = []
	for tech_id: String in content.techniques.keys():
		var tech: Dictionary = content.techniques[tech_id]
		if str(tech.get("sect_id", "")) == "" and not owned.has(tech_id):
			if content.realm_order(str(tech.get("realm_id", ""))) <= order:
				open.append(tech_id)
	if not open.is_empty():
		var pick: String = open[rng.randi_range(0, open.size() - 1)]
		Loadout.learn(state, content, pick)
		found.append({"kind": "technique", "id": pick})
	return found


static func _chance(content: ContentDB, rng: SimRng, key: String, auto: bool) -> bool:
	var chance: float = content.world_float(key, 0.0)
	if auto:
		chance *= content.world_float("drop_wander_mult", 0.25)
	return rng.randf() < chance


## Bonus materials stop piling up past a soft cap and never overflow the bag.
static func _give(
	state: GameState, content: ContentDB, item_id: String, found: Array[Dictionary]
) -> void:
	if ItemBag.count(state, item_id) >= content.world_float("drop_stack_keep", 30.0):
		return
	if ItemBag.add(state, content, item_id, 1.0):
		found.append({"kind": "item", "id": item_id})


## Prefers an artifact the cultivator does not own yet.
static func _artifact(
	state: GameState, content: ContentDB, rng: SimRng, region_id: String, found: Array[Dictionary]
) -> void:
	var list: Array = region(content, region_id).get("artifacts", [])
	var owned: Dictionary = {}
	for row: Dictionary in state.owned_artifacts:
		owned[str(row.get("def_id", ""))] = true
	var open: Array[String] = []
	for raw: Variant in list:
		if not owned.has(str(raw)):
			open.append(str(raw))
	if open.is_empty():
		return
	var pick: String = open[rng.randi_range(0, open.size() - 1)]
	if ArtifactFlow.grant(state, content, pick, rng) != "":
		found.append({"kind": "artifact", "id": pick})


## What a node may yield, for the map sheet.
static func preview(state: GameState, content: ContentDB, node_id: String) -> Dictionary:
	var node: Dictionary = content.nodes.get(node_id, {})
	var kind: String = str(node.get("kind", ""))
	var items: Array[String] = []
	var enemy_id: String = next_enemy(state, content, node_id)
	var teach: String = ""
	if enemy_id != "":
		var row: Dictionary = (content.drops.get("enemies", {}) as Dictionary).get(enemy_id, {})
		for key: String in ["mat", "extra"]:
			if row.has(key):
				items.append(str(row[key]))
		teach = str(row.get("teach", ""))
		if Loadout.known(state, content).has(teach):
			teach = ""
	elif kind == "gather" or kind == "treasure":
		if node.has("gather_item"):
			items.append(str(node["gather_item"]))
		var table: Dictionary = region(content, str(node.get("region_id", "")))
		for raw: Variant in table.get("cache" if kind == "treasure" else "gather", []):
			if not items.has(str(raw)):
				items.append(str(raw))
	return {"enemy": enemy_id, "items": items, "teach": teach}
