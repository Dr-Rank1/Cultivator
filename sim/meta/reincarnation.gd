class_name Reincarnation
extends RefCounted

## Chosen reincarnation, last-life summary, and carry-over.


static func unlocked(state: GameState, content: ContentDB) -> bool:
	return content.realm_order(state.realm_id) >= content.realm_order("core_formation")


static func insight_gain(state: GameState, content: ContentDB) -> float:
	var realm_part: float = (
		float(content.realm_order(state.realm_id) + 1)
		* float(content.meta_tuning.get("reincarnation_realm_insight", 10))
	)
	var stages: float = float(_stages_cleared(state, content))
	var stage_part: float = (
		stages * float(content.meta_tuning.get("reincarnation_stage_insight", 2))
	)
	var trib_part: float = floor(float(state.tribulation_insight) / 10.0)
	var karma_part: float = (
		maxf(state.karma, 0.0) * float(content.meta_tuning.get("reincarnation_karma_insight", 0.05))
	)
	return realm_part + stage_part + trib_part + karma_part


static func summary(state: GameState, content: ContentDB) -> Dictionary:
	return {
		"name": state.cultivator_name,
		"realm_id": state.realm_id,
		"stage_index": state.stage_index,
		"age_years": state.age_years,
		"insight_gain": insight_gain(state, content),
		"bestiary": state.bestiary.size(),
		"achievements": state.achievements.size(),
		"lives": state.lives_lived + 1,
	}


static func begin_next(
	state: GameState, rng: SimRng, content: ContentDB, clock: SimClock, events: EventLog
) -> GameState:
	var gain: float = insight_gain(state, content)
	var next: GameState = GameState.new()
	MetaPersist.copy_meta(state, next)
	next.seed = state.seed
	next.dao_insight = state.dao_insight + gain
	next.lives_lived = state.lives_lived + 1
	next.last_life = summary(state, content)
	next.last_life["insight_gain"] = gain
	next.last_unix = clock.unix_seconds()
	next.rerolls_left = (
		int(content.tuning_float("root_free_rerolls", 3.0))
		+ int(DaoTree.bonus(state, content, "rerolls"))
	)
	LifeFlow.roll_root(next, rng, content)
	DaoTree.apply(next, content)
	events.push(SimEvent.new("reincarnated", {"insight": gain}))
	return next


static func apply_start_gifts(state: GameState, content: ContentDB) -> void:
	state.stones += DaoTree.bonus(state, content, "start_stones")
	state.insight += DaoTree.bonus(state, content, "start_insight")
	state.contribution += DaoTree.bonus(state, content, "start_contrib")
	state.tribulation_insight += int(DaoTree.bonus(state, content, "trib_insight"))
	state.dao_heart += DaoTree.bonus(state, content, "dao_heart")
	var herbs: float = DaoTree.bonus(state, content, "start_herbs")
	if herbs > 0.0:
		ItemBag.add(state, content, "herbs", herbs)
	if state.origin_id == "wanderer":
		state.wander_on = true
		state.stones += 20.0
	elif state.origin_id == "hermit":
		state.karma -= 10.0


static func _stages_cleared(state: GameState, content: ContentDB) -> int:
	var total: int = state.stage_index
	var order: int = content.realm_order(state.realm_id)
	for realm_id: String in content.realms.keys():
		if content.realm_order(realm_id) < order:
			total += content.stage_count(realm_id)
	return total
