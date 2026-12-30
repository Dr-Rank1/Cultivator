class_name WorldFlow
extends RefCounted

## Explore, Wander, hunt rewards, and offline gather.


static func explore(
	state: GameState, content: ContentDB, rng: SimRng, node_id: String
) -> SimResult:
	var block: String = WorldMath.block_key(state, content, node_id)
	if block != "":
		return SimResult.fail(block)
	var node: Dictionary = WorldMath.node_record(content, node_id)
	var kind: String = str(node.get("kind", ""))
	state.pending_node = node_id
	match kind:
		"hunt", "boss":
			state.pending_fight = WorldDrops.next_enemy(state, content, node_id)
			return SimResult.success_data(
				{"action": "fight", "enemy_id": state.pending_fight, "node_id": node_id}
			)
		"gather":
			return _gather(state, content, rng, node_id, 1.0)
		"treasure":
			return _treasure(state, content, rng, node_id)
		"event":
			var event: Dictionary = EventPreconditions.pick_for_region(
				state, content, str(node.get("region_id", ""))
			)
			return (
				SimResult
				. success_data(
					{
						"action": "event",
						"event_id": str(event.get("id", "")),
						"file": str(event.get("file", "")),
						"node_id": node_id,
					}
				)
			)
		_:
			return SimResult.fail("error.unknown_node")


static func finish_fight(
	state: GameState,
	content: ContentDB,
	rng: SimRng,
	victory: bool,
	mult: float = 1.0,
	auto: bool = false
) -> SimResult:
	var node_id: String = state.pending_node
	var enemy_id: String = state.pending_fight
	state.pending_fight = ""
	state.pending_node = ""
	if victory and enemy_id != "":
		state.bestiary[enemy_id] = true
	if not victory or node_id == "":
		return SimResult.success_data({"action": "fight_end", "victory": victory})
	var node: Dictionary = WorldMath.node_record(content, node_id)
	if str(node.get("kind", "")) == "boss":
		Achievements.mark(state, "boss")
	TutorialFlow.advance(state, content, "loot_pill")
	var loot_id: String = str(node.get("loot_id", ""))
	var rolled: Dictionary = {"item": "", "amount": 0.0}
	if loot_id != "" and content.loot_tables.has(loot_id):
		rolled = LootRoll.roll(content.loot_tables[loot_id], rng)
		_grant_drop(
			state,
			content,
			rng,
			str(rolled.get("item", "")),
			float(rolled.get("amount", 0.0)) * mult
		)
	var bonus: Array[Dictionary] = WorldDrops.after_fight(
		state, content, rng, node_id, enemy_id, auto
	)
	WorldMath.mark_cooldown(state, content, node_id)
	_add_progress(state, str(node.get("region_id", "")))
	return _loot_result(rolled, node_id, bonus)


static func _loot_result(
	rolled: Dictionary, node_id: String, bonus: Array[Dictionary]
) -> SimResult:
	return (
		SimResult
		. success_data(
			{
				"action": "loot",
				"item": str(rolled.get("item", "")),
				"amount": float(rolled.get("amount", 0.0)),
				"node_id": node_id,
				"bonus": bonus,
			}
		)
	)


static func finish_event(state: GameState, content: ContentDB, event_id: String) -> void:
	if event_id != "":
		state.completed_events[event_id] = true
		state.codex[event_id] = true
		MetaFlow.track(state, content, "event")
	var node_id: String = state.pending_node
	state.pending_node = ""
	if node_id != "":
		WorldMath.mark_cooldown(state, content, node_id)
		var node: Dictionary = WorldMath.node_record(content, node_id)
		_add_progress(state, str(node.get("region_id", "")))


static func set_wander(state: GameState, content: ContentDB, enabled: bool) -> SimResult:
	if not state.life_started or state.dead:
		return SimResult.fail("ui.break_no_life")
	state.wander_on = enabled
	if enabled:
		MetaFlow.track(state, content, "wander")
	return SimResult.success_data({"wander_on": state.wander_on})


static func tick_wander(state: GameState, content: ContentDB, rng: SimRng, seconds: float) -> void:
	SpiritPuppet.tick(state, content, rng, seconds)
	if not state.wander_on or not state.life_started or state.dead:
		return
	if state.pending_fight != "" or state.pending_node != "":
		return
	state.wander_accum += seconds
	var interval: float = content.world_float("wander_interval_s", 8.0)
	while state.wander_accum >= interval:
		state.wander_accum -= interval
		var node_id: String = WanderPolicy.next_node(state, content)
		if node_id == "":
			return
		var node: Dictionary = WorldMath.node_record(content, node_id)
		var kind: String = str(node.get("kind", ""))
		if kind == "event" or kind == "boss":
			return
		var mult: float = 1.0 + DaoTree.bonus(state, content, "wander_loot")
		if kind == "gather" and WorldMath.block_key(state, content, node_id) == "":
			_gather(state, content, rng, node_id, mult, true)
			continue
		if kind == "treasure" and WorldMath.block_key(state, content, node_id) == "":
			_treasure(state, content, rng, node_id, mult, true)
			continue
		explore(state, content, rng, node_id)
		if kind == "hunt":
			finish_fight(state, content, rng, true, mult, true)


static func apply_offline_wander(
	state: GameState, content: ContentDB, rng: SimRng, seconds: float
) -> void:
	SpiritPuppet.run_offline(state, content, rng, seconds)
	if not state.wander_on or seconds <= 0.0:
		return
	var interval: float = content.world_float("wander_interval_s", 8.0)
	if interval <= 0.0:
		return
	var steps: int = int(seconds / interval)
	var mult: float = content.world_float("wander_offline_loot_mult", 0.35)
	mult *= 1.0 + DaoTree.bonus(state, content, "wander_loot")
	for _i: int in steps:
		var herbs: float = float(
			rng.randi_range(
				int(content.world_float("gather_herbs_min", 1.0)),
				int(content.world_float("gather_herbs_max", 3.0))
			)
		)
		LootRoll.grant(state, "herbs", herbs * mult)


static func _gather(
	state: GameState,
	content: ContentDB,
	rng: SimRng,
	node_id: String,
	mult: float,
	auto: bool = false
) -> SimResult:
	var herbs: float = (
		float(
			rng.randi_range(
				int(content.world_float("gather_herbs_min", 1.0)),
				int(content.world_float("gather_herbs_max", 3.0))
			)
		)
		* mult
	)
	var stones: float = float(
		rng.randi_range(
			int(content.world_float("gather_stones_min", 1.0)),
			int(content.world_float("gather_stones_max", 3.0))
		)
	)
	LootRoll.grant(state, "herbs", herbs)
	LootRoll.grant(state, "stones", stones * mult)
	var node: Dictionary = WorldMath.node_record(content, node_id)
	var named: String = str(node.get("gather_item", ""))
	if named != "":
		LootRoll.grant(state, named, mult)
	WorldMath.mark_cooldown(state, content, node_id)
	_add_progress(state, str(node.get("region_id", "")))
	state.pending_node = ""
	MetaFlow.track(state, content, "gather")
	TutorialFlow.advance(state, content, "loot_pill")
	var bonus: Array[Dictionary] = WorldDrops.after_node(state, content, rng, node_id, auto)
	if named != "":
		bonus.push_front({"kind": "item", "id": named})
	return (
		SimResult
		. success_data(
			{
				"action": "loot",
				"item": "herbs",
				"amount": herbs,
				"stones": stones,
				"node_id": node_id,
				"bonus": bonus,
			}
		)
	)


static func _treasure(
	state: GameState,
	content: ContentDB,
	rng: SimRng,
	node_id: String,
	mult: float = 1.0,
	auto: bool = false
) -> SimResult:
	var node: Dictionary = WorldMath.node_record(content, node_id)
	var loot_id: String = str(node.get("loot_id", "tier1"))
	var rolled: Dictionary = {"item": "stones", "amount": 1.0}
	if content.loot_tables.has(loot_id):
		rolled = LootRoll.roll(content.loot_tables[loot_id], rng)
	_grant_drop(
		state, content, rng, str(rolled.get("item", "")), float(rolled.get("amount", 0.0)) * mult
	)
	var bonus: Array[Dictionary] = []
	var story: String = _grant_story_artifact(state, content, rng, node_id)
	if story != "":
		bonus.append({"kind": "artifact", "id": story})
	bonus.append_array(WorldDrops.after_node(state, content, rng, node_id, auto))
	TutorialFlow.advance(state, content, "loot_pill")
	WorldMath.mark_cooldown(state, content, node_id)
	_add_progress(state, str(node.get("region_id", "")))
	state.pending_node = ""
	return _loot_result(rolled, node_id, bonus)


static func _grant_drop(
	state: GameState, content: ContentDB, rng: SimRng, item_id: String, amount: float
) -> void:
	if content.artifacts.has(item_id):
		ArtifactFlow.grant(state, content, item_id, rng)
		return
	LootRoll.grant(state, item_id, amount)


static func _grant_story_artifact(
	state: GameState, content: ContentDB, rng: SimRng, node_id: String
) -> String:
	var story: Dictionary = {"woods_cache": "reed_sword", "peaks_cache": "iron_saber"}
	var def_id: String = str(story.get(node_id, ""))
	if def_id == "" or bool(state.flags.get("got_" + def_id, false)):
		return ""
	ArtifactFlow.grant(state, content, def_id, rng)
	state.flags["got_" + def_id] = true
	return def_id


static func _add_progress(state: GameState, region_id: String) -> void:
	if region_id == "":
		return
	state.region_progress[region_id] = int(state.region_progress.get(region_id, 0)) + 1
