class_name RelicStack
extends RefCounted

## Run-scoped relic bonuses with hard caps.


static func totals(state: GameState, content: ContentDB) -> Dictionary:
	var atk: float = 1.0
	var hp: float = 1.0
	var cooldown: float = 1.0
	var taken: float = 1.0
	var heal: float = 0.0
	var relics: Array[String] = owned(state)
	var tag_counts: Dictionary = {}
	for relic_id: String in relics:
		var row: Dictionary = content.relics.get(relic_id, {})
		if row.is_empty():
			continue
		atk *= float(row.get("atk_mult", 1.0))
		hp *= float(row.get("hp_mult", 1.0))
		cooldown *= float(row.get("cooldown_mult", 1.0))
		taken *= float(row.get("taken_mult", 1.0))
		heal += float(row.get("heal_frac", 0.0))
		if str(row.get("element", "")) == state.root_primary:
			atk *= 1.04
		_count_tags(tag_counts, row.get("tags", []))
	if _has_triple(tag_counts):
		atk *= 1.08
	var damage_cap: float = float(content.secret_tuning.get("damage_cap", 2.2))
	var hp_cap: float = float(content.secret_tuning.get("hp_cap", 2.0))
	var cd_floor: float = float(content.secret_tuning.get("cooldown_floor", 0.55))
	var taken_floor: float = float(content.secret_tuning.get("taken_floor", 0.35))
	return {
		"atk": minf(atk, damage_cap),
		"hp": minf(hp, hp_cap),
		"cooldown": maxf(cooldown, cd_floor),
		"taken": maxf(taken, taken_floor),
		"heal": minf(heal, 0.35),
	}


static func owned(state: GameState) -> Array[String]:
	var ids: Array[String] = []
	var raw: Variant = state.realm_run.get("relics", [])
	if typeof(raw) != TYPE_ARRAY:
		return ids
	for item: Variant in raw:
		ids.append(str(item))
	return ids


static func offer(state: GameState, content: ContentDB, rng: SimRng) -> Array[String]:
	var pool: Array[String] = []
	var have: Array[String] = owned(state)
	for relic_id: String in content.relics.keys():
		if not have.has(relic_id):
			pool.append(relic_id)
	pool.sort()
	rng.shuffle(pool)
	var picks: Array[String] = []
	for relic_id: String in pool:
		picks.append(relic_id)
		if picks.size() >= 3:
			break
	return picks


static func _count_tags(counts: Dictionary, raw: Variant) -> void:
	if typeof(raw) != TYPE_ARRAY:
		return
	for tag_raw: Variant in raw:
		var tag: String = str(tag_raw)
		counts[tag] = int(counts.get(tag, 0)) + 1


static func _has_triple(counts: Dictionary) -> bool:
	for tag: String in counts.keys():
		if int(counts[tag]) >= 3:
			return true
	return false
