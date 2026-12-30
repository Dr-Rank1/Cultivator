class_name LifeFlow
extends RefCounted

## New-life commands: root, name, origin, begin, and Karmic Return.


static func roll_root(state: GameState, rng: SimRng, content: ContentDB) -> void:
	var root: SpiritRoot = SpiritRoot.roll(rng, content)
	state.root_tier = root.tier
	state.root_weights = root.to_weights()
	state.root_primary = root.primary


static func reroll(state: GameState, rng: SimRng, content: ContentDB) -> SimResult:
	if state.life_started:
		return SimResult.fail("error.life_started")
	if state.rerolls_left <= 0:
		return SimResult.fail("error.no_rerolls")
	state.rerolls_left -= 1
	roll_root(state, rng, content)
	return SimResult.success_data({"tier": state.root_tier})


static func assign_name(state: GameState, content: ContentDB, raw_name: String) -> SimResult:
	var cleaned: String = raw_name.strip_edges()
	var limit: int = int(content.tuning_float("name_max_chars", 16.0))
	if cleaned.is_empty() or cleaned.length() > limit:
		return SimResult.fail("error.need_name")
	state.cultivator_name = cleaned
	return SimResult.success()


static func choose_origin(state: GameState, content: ContentDB, origin_id: String) -> SimResult:
	if not content.origins.has(origin_id):
		return SimResult.fail("error.need_origin")
	if origin_id == "wanderer" or origin_id == "hermit":
		if not state.unlocked_origins.has(origin_id):
			return SimResult.fail("error.origin_locked")
	state.pending_origin = origin_id
	return SimResult.success()


static func begin(
	state: GameState, rng: SimRng, content: ContentDB, clock: SimClock, events: EventLog
) -> SimResult:
	if state.life_started:
		return SimResult.fail("error.life_started")
	if state.cultivator_name.is_empty():
		return SimResult.fail("error.need_name")
	if not content.origins.has(state.pending_origin):
		return SimResult.fail("error.need_origin")
	if state.root_tier == "":
		roll_root(state, rng, content)
	state.origin_id = state.pending_origin
	state.life_started = true
	state.dead = false
	state.qi = 0.0
	state.stage_index = 0
	state.realm_id = "body_tempering"
	state.dao_heart = content.trib_float("dao_heart_start", 50.0)
	state.known_techniques = ["basic_strike"]
	state.age_years = 0.0
	var start_years: float = content.tuning_float("lifespan_start_years", 80.0)
	state.lifespan_years = start_years + content.lifespan_add("body_tempering")
	_apply_origin(state, content, state.origin_id)
	Reincarnation.apply_start_gifts(state, content)
	DaoTree.apply(state, content)
	if state.lives_lived <= 0:
		state.lives_lived = 1
	state.last_unix = clock.unix_seconds()
	events.push(SimEvent.new("life_begun", {"name": state.cultivator_name}))
	return SimResult.success()


static func karmic_return(
	sim_state: GameState, rng: SimRng, content: ContentDB, clock: SimClock, events: EventLog
) -> GameState:
	var kept_insight: float = (
		sim_state.insight + content.tuning_float("karmic_return_insight", 12.0)
	)
	var next: GameState = GameState.new()
	MetaPersist.copy_meta(sim_state, next)
	next.seed = sim_state.seed
	next.insight = kept_insight
	next.rerolls_left = int(content.tuning_float("root_free_rerolls", 3.0))
	next.rerolls_left += int(DaoTree.bonus(sim_state, content, "rerolls"))
	next.last_unix = clock.unix_seconds()
	roll_root(next, rng, content)
	DaoTree.apply(next, content)
	events.push(SimEvent.new("karmic_return", {"insight": kept_insight}))
	return next


static func _apply_origin(state: GameState, content: ContentDB, origin_id: String) -> void:
	match origin_id:
		"orphan":
			state.insight += content.tuning_float("origin_orphan_insight", 8.0)
			state.stones += content.tuning_float("origin_orphan_stones", 20.0)
		"sect_disciple":
			var gifts: Dictionary = (content.origins[origin_id] as Dictionary).get("techniques", {})
			Loadout.learn(state, content, str(gifts.get(state.root_primary, "")))
			state.contribution += content.tuning_float("origin_disciple_contribution", 10.0)
		"merchant_heir":
			state.stones += content.tuning_float("origin_merchant_stones", 80.0)
			ItemBag.add(state, content, "herbs", content.tuning_float("origin_merchant_herbs", 6.0))
		"fallen_noble":
			state.hp_bonus += content.tuning_float("origin_noble_hp_bonus", 0.10)
			state.atk_bonus += content.tuning_float("origin_noble_atk_bonus", 0.10)
			state.karma += content.tuning_float("origin_noble_karma", -4.0)
		"hermit":
			pass
