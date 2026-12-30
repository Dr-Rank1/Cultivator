class_name NextGoal
extends RefCounted

## Picks the single best next step. Returns {kind, key, name_key, tab, id}.


static func pick(state: GameState, content: ContentDB) -> Dictionary:
	if not state.life_started or state.dead:
		return _goal("rebirth", "cultivate")
	var block: String = CultivationMath.breakthrough_block_key(state, content)
	if block == "":
		if CultivationMath.at_major_gate(state, content):
			var next: String = content.next_realm_id(state.realm_id)
			return _goal("tribulation", "cultivate", content.realm_name_key(next))
		return _goal("breakthrough", "cultivate")
	var found: Dictionary = {}
	if block == "ui.tribulation_need_pill":
		found = _gate(state, content)
	if found.is_empty():
		found = _chore(state, content)
	if found.is_empty():
		found = _growth(state, content)
	return found if not found.is_empty() else _goal("meditate", "cultivate")


static func _goal(kind: String, tab: String, name_key: String = "", id: String = "") -> Dictionary:
	return {"kind": kind, "key": "goal." + kind, "name_key": name_key, "tab": tab, "id": id}


static func _name(table: Dictionary, id: String) -> String:
	return str((table.get(id, {}) as Dictionary).get("name_key", ""))


static func _gate(state: GameState, content: ContentDB) -> Dictionary:
	var pill: String = str((content.honors.get("gates", {}) as Dictionary).get(state.realm_id, ""))
	var recipe: Dictionary = content.recipes.get(pill, {})
	if recipe.is_empty():
		return {}
	if pill in [state.furnace_recipe, state.furnace_recipe_b]:
		return _goal("brewing", "cave", _name(content.items, pill), pill)
	if AlchemyFlow.can_afford(state, recipe):
		return _goal("brew", "cave", _name(content.items, pill), pill)
	var cost: Dictionary = recipe.get("cost", {})
	for item_id: String in cost:
		if ItemBag.count(state, item_id) + 0.0001 < float(cost[item_id]):
			var node_id: String = source_of(state, content, item_id)
			if node_id != "":
				return _goal("seek", "adventure", _name(content.items, item_id), node_id)
	return _goal("insight", "adventure", _name(content.items, pill), pill)


## The open node most likely to yield an item, newest region first.
static func source_of(state: GameState, content: ContentDB, item_id: String) -> String:
	var best: String = ""
	var top: float = 0.0
	for region_id: String in _regions(state, content):
		for raw: Variant in content.region(region_id).get("nodes", []):
			var node: Dictionary = content.nodes.get(str(raw), {})
			var odds: float = _odds(content, node, item_id)
			if odds > top:
				top = odds
				best = str(raw)
	return best


static func _odds(content: ContentDB, node: Dictionary, item_id: String) -> float:
	var kind: String = str(node.get("kind", ""))
	if kind == "gather":
		if str(node.get("gather_item", "")) == item_id:
			return 1.0
		return 0.9 if item_id == "herbs" else 0.0
	var table: Dictionary = content.loot_tables.get(str(node.get("loot_id", "")), {})
	var total: float = 0.0
	var mine: float = 0.0
	for roll: Dictionary in table.get("rolls", []):
		total += float(roll.get("weight", 0.0))
		if str(roll.get("item", "")) == item_id:
			mine += float(roll.get("weight", 0.0))
	var odds: float = mine / total if total > 0.0 else 0.0
	return odds * 0.5 if kind == "boss" else odds


static func _regions(state: GameState, content: ContentDB) -> Array[String]:
	var ids: Array[String] = []
	for region_id: String in content.region_order:
		if WorldMath.region_unlocked(state, content, region_id):
			ids.push_front(region_id)
	return ids


static func _chore(state: GameState, content: ContentDB) -> Dictionary:
	for row: Dictionary in Claims.open(state, content):
		if str(row["group"]) != "learn":
			return _goal("claim", str(Claims.GROUPS[row["group"]]), "", str(row["group"]))
	if state.injured:
		for item_id: String in state.inventory:
			if str((content.items.get(item_id, {}) as Dictionary).get("use", "")) == "heal":
				return _goal("heal", "cultivate", _name(content.items, item_id), item_id)
	for region_id: String in _regions(state, content):
		if int(state.region_progress.get(region_id, 0)) == 0:
			return _goal("explore", "adventure", _name(content.regions, region_id), region_id)
	return {}


static func _growth(state: GameState, content: ContentDB) -> Dictionary:
	var learn: Array[String] = Claims.learnable(state, content)
	if not learn.is_empty():
		return _goal("learn", "sect", _name(content.techniques, learn[0]), learn[0])
	var gear: Array[String] = GearAdvice.suggestions(state, content)
	if not gear.is_empty():
		var def_id: String = str(ArtifactFlow.find(state, gear[0]).get("def_id", ""))
		return _goal("equip", "cave", _name(content.artifacts, def_id), gear[0])
	if state.cave_queue.is_empty():
		for building_id: String in content.cave_buildings:
			if CaveFlow.build_block(state, content, building_id) == "":
				var title: String = _name(content.cave_buildings, building_id)
				return _goal("build", "cave", title, building_id)
	return _teacher(state, content)


static func _teacher(state: GameState, content: ContentDB) -> Dictionary:
	var regions: Array[String] = _regions(state, content)
	if regions.is_empty():
		return {}
	var table: Dictionary = content.drops.get("enemies", {})
	var owned: Array[String] = Loadout.known(state, content)
	for raw: Variant in content.region(regions[0]).get("nodes", []):
		if str((content.nodes.get(str(raw), {}) as Dictionary).get("kind", "")) != "hunt":
			continue
		var enemy_id: String = WorldDrops.next_enemy(state, content, str(raw))
		var teach: String = str((table.get(enemy_id, {}) as Dictionary).get("teach", ""))
		if teach != "" and not owned.has(teach):
			return _goal("hunt", "adventure", _name(content.enemies, enemy_id), str(raw))
	return {}
