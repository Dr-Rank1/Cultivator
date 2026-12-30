class_name RealmFlow
extends RefCounted

## Secret Realm run commands, rewards, and fight resolution.


static func unlocked(state: GameState, content: ContentDB) -> bool:
	var need: String = str(content.secret_tuning.get("unlock_realm", "core_formation"))
	return content.realm_order(state.realm_id) >= content.realm_order(need)


static func active(state: GameState) -> bool:
	return not state.realm_run.is_empty() and str(state.realm_run.get("phase", "")) != ""


static func in_fight(state: GameState) -> bool:
	return active(state) and str(state.realm_run.get("phase", "")) == "fight"


static func owns(kind: String) -> bool:
	return (
		[
			"realm_start",
			"realm_enter",
			"realm_pick",
			"realm_rest",
			"realm_treasure",
			"realm_event",
			"realm_buy",
			"realm_leave",
			"realm_abandon",
			"realm_close",
		]
		. has(kind)
	)


static func handle(
	state: GameState, content: ContentDB, rng: SimRng, command: SimCommand
) -> SimResult:
	var result: SimResult = SimResult.fail("error.unknown_command")
	match command.kind:
		"realm_start":
			var run_seed: int = int(command.payload.get("seed", 0))
			if run_seed <= 0:
				run_seed = rng.randi_range(1, int(content.secret_tuning.get("seed_max", 999999)))
			result = start(state, content, int(command.payload.get("tier", 1)), run_seed)
		"realm_leave":
			result = RealmNodes.leave(state, content, rng)
		"realm_enter":
			result = enter(state, content)
		"realm_pick":
			result = pick(state, content, rng, str(command.payload.get("relic_id", "")))
		"realm_rest":
			result = RealmNodes.resolve_safe(state, content, rng, "rest")
		"realm_treasure":
			result = RealmNodes.resolve_safe(state, content, rng, "treasure")
		"realm_event":
			result = RealmNodes.event_choice(
				state, content, rng, str(command.payload.get("choice", ""))
			)
		"realm_buy":
			result = RealmNodes.buy(state, content, rng)
		"realm_abandon":
			result = abandon(state, content)
		"realm_close":
			result = close_summary(state)
		_:
			result = SimResult.fail("error.unknown_command")
	if result.ok:
		settle(state, content)
	return result


static func settle(state: GameState, content: ContentDB) -> void:
	if str(state.realm_run.get("phase", "")) != "summary":
		return
	_grant(state, content, bool(state.realm_run.get("cleared", false)))


static func start(state: GameState, content: ContentDB, tier: int, seed_value: int) -> SimResult:
	if not unlocked(state, content):
		return SimResult.fail("error.realm_locked")
	if active(state):
		return SimResult.fail("error.realm_busy")
	if tier < 1 or tier > 3:
		return SimResult.fail("error.realm_tier")
	if tier > 1 and state.realm_tier_cleared < tier - 1:
		return SimResult.fail("error.realm_tier")
	var run_seed: int = seed_value if seed_value != 0 else state.seed + state.tick + 17
	state.realm_run = RealmGraph.build(content, run_seed, tier)
	return SimResult.success()


static func enter(state: GameState, _content: ContentDB) -> SimResult:
	if not active(state) or str(state.realm_run.get("phase", "")) != "map":
		return SimResult.fail("error.realm_none")
	var node: Dictionary = RealmNodes.current(state)
	var kind: String = str(node.get("kind", ""))
	if kind == "combat" or kind == "elite" or kind == "boss":
		state.realm_run["phase"] = "fight"
		state.pending_fight = str(node.get("enemy_id", ""))
		return SimResult.success_data({"action": "fight", "enemy_id": state.pending_fight})
	return SimResult.fail("error.unknown_command")


static func pick(
	state: GameState, _content: ContentDB, _rng: SimRng, relic_id: String
) -> SimResult:
	if str(state.realm_run.get("phase", "")) != "offer":
		return SimResult.fail("error.realm_none")
	var offers: Variant = state.realm_run.get("offers", [])
	if typeof(offers) != TYPE_ARRAY or not (offers as Array).has(relic_id):
		return SimResult.fail("error.realm_pick")
	var relics: Array = state.realm_run.get("relics", [])
	relics.append(relic_id)
	state.realm_run["relics"] = relics
	RealmNodes.after_pick(state)
	return SimResult.success()


static func on_fight_end(state: GameState, content: ContentDB, rng: SimRng, victory: bool) -> void:
	if not in_fight(state):
		return
	state.realm_run.erase("duel")
	if not victory:
		state.realm_run["hp_ratio"] = 0.0
		state.realm_run["phase"] = "summary"
		state.realm_run["cleared"] = false
		settle(state, content)
		return
	if float(state.realm_run.get("hp_ratio", 0.0)) <= 0.0:
		state.realm_run["hp_ratio"] = 0.72
	RealmNodes.finish_floor(state, content, rng)
	settle(state, content)


static func abandon(state: GameState, content: ContentDB) -> SimResult:
	if not active(state):
		return SimResult.fail("error.realm_none")
	state.realm_run.erase("duel")
	state.realm_run["abandoned"] = true
	state.realm_run["cleared"] = false
	state.realm_run["phase"] = "summary"
	settle(state, content)
	return SimResult.success()


static func close_summary(state: GameState) -> SimResult:
	if str(state.realm_run.get("phase", "")) != "summary":
		return SimResult.fail("error.realm_none")
	if bool(state.realm_run.get("cleared", false)):
		var tier: int = int(state.realm_run.get("tier", 1))
		state.realm_tier_cleared = maxi(state.realm_tier_cleared, tier)
	state.realm_run = {}
	state.pending_fight = ""
	return SimResult.success()


static func _grant(state: GameState, content: ContentDB, cleared: bool) -> void:
	if bool(state.realm_run.get("paid", false)):
		return
	state.realm_run["paid"] = true
	var floors: int = int(state.realm_run.get("index", 0))
	var keep: float = 1.0 if cleared else float(content.secret_tuning.get("abandon_keep_frac", 0.5))
	var marks: float = float(state.realm_run.get("marks", 0.0))
	state.stones += marks * keep
	var scale: float = keep * (1.0 if cleared else float(floors) / 12.0)
	state.insight += float(content.secret_tuning.get("clear_insight", 8)) * scale
	state.dao_insight += float(content.secret_tuning.get("clear_dao", 4)) * scale
	ItemBag.add(
		state, content, "spirit_ore", float(content.secret_tuning.get("clear_ore", 2)) * scale
	)
	if cleared:
		state.stones += float(content.secret_tuning.get("clear_stones", 18))
		state.realm_run["bonus"] = WorldDrops.after_secret(
			state, content, int(state.realm_run.get("tier", 1)), int(state.realm_run.get("seed", 1))
		)
