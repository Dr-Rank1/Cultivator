class_name BotActions
extends RefCounted

## Hunt, gather, brew, tribulation, cave, sect, and Secret Realm actions.


static func count(sim: GameSim, item_id: String) -> float:
	return ItemBag.count(sim.state, item_id)


static func node_of_kind(sim: GameSim, content: ContentDB, kind: String) -> String:
	var realm: int = content.realm_order(sim.state.realm_id)
	var open: Array[String] = []
	for region_id: String in content.region_order:
		var region: Dictionary = content.region(region_id)
		if content.realm_order(str(region.get("unlock_realm", ""))) > realm:
			continue
		var nodes: Variant = region.get("nodes", [])
		if typeof(nodes) != TYPE_ARRAY:
			continue
		for node_raw: Variant in nodes:
			var node_id: String = str(node_raw)
			var node: Dictionary = content.nodes.get(node_id, {})
			if str(node.get("kind", "")) != kind or WorldMath.on_cooldown(sim.state, node_id):
				continue
			open.append(node_id)
			if kind == "hunt" and sim.state.realm_id == "qi_condensation":
				var loot_id: String = str(node.get("loot_id", ""))
				if loot_id == "tier1" or loot_id == "tier2":
					if WorldMath.block_key(sim.state, content, node_id) == "":
						return node_id
	# The last ready node in map order wins.
	for i: int in range(open.size() - 1, -1, -1):
		if WorldMath.block_key(sim.state, content, open[i]) == "":
			return open[i]
	return ""


static func explore_kind(sim: GameSim, content: ContentDB, kind: String) -> SimResult:
	var node_id: String = node_of_kind(sim, content, kind)
	if node_id == "":
		return SimResult.fail("ui.node_cooldown")
	return sim.apply_command(SimCommand.new("explore_node", {"node_id": node_id}))


static func fight(
	sim: GameSim, content: ContentDB, policy: String, seed_value: int, assist: bool = false
) -> bool:
	var enemy_id: String = sim.state.pending_fight
	if enemy_id == "":
		return false
	var loadout: Array[String] = Loadout.active(sim.state, content)
	var rng: SimRng = SimRng.new(seed_value)
	var combat: CombatSim = CombatSim.new(rng, content)
	combat.start(enemy_id, loadout, sim.state.realm_id, assist)
	ItemMods.apply_combat(combat, sim.state, content)
	var guard: int = 0
	while combat.state.outcome == "ongoing" and guard < 4000:
		CombatPolicy.act(combat, policy)
		combat.tick()
		guard += 1
	var win: bool = combat.state.outcome == "victory"
	sim.apply_command(SimCommand.new("finish_fight", {"victory": win}))
	return win


static func brew_needed(sim: GameSim, content: ContentDB) -> bool:
	if not AlchemyMath.unlocked(sim.state, content):
		return false
	if sim.state.furnace_recipe != "":
		return false
	var recipe_id: String = _wanted_recipe(sim)
	if recipe_id == "":
		return false
	return sim.apply_command(SimCommand.new("brew", {"recipe_id": recipe_id})).ok


static func tend_lifespan(sim: GameSim, content: ContentDB) -> bool:
	var left: float = sim.state.lifespan_years - sim.state.age_years
	if left > 40.0:
		if sim.state.wander_on:
			return false
		return sim.apply_command(SimCommand.new("set_wander", {"enabled": true})).ok
	if sim.state.wander_on:
		sim.apply_command(SimCommand.new("set_wander", {"enabled": false}))
	if count(sim, "longevity_pill") >= 1.0:
		return sim.apply_command(SimCommand.new("use_pill", {"item_id": "longevity_pill"})).ok
	if sim.state.furnace_recipe == "" and AlchemyMath.unlocked(sim.state, content):
		sim.apply_command(SimCommand.new("brew", {"recipe_id": "longevity_pill"}))
	return true


static func heal_injury(sim: GameSim, content: ContentDB) -> bool:
	if not sim.state.injured:
		return false
	if count(sim, "heal_pill") < 1.0:
		if sim.state.furnace_recipe == "" and AlchemyMath.unlocked(sim.state, content):
			sim.apply_command(SimCommand.new("brew", {"recipe_id": "heal_pill"}))
		return false
	return sim.apply_command(SimCommand.new("use_pill", {"item_id": "heal_pill"})).ok


static func use_qi_pill(sim: GameSim) -> bool:
	if sim.state.pill_qi_left_s > 20.0:
		return false
	if count(sim, "qi_pill") < 1.0:
		return false
	return sim.apply_command(SimCommand.new("use_pill", {"item_id": "qi_pill"})).ok


static func tribulate(
	sim: GameSim,
	content: ContentDB,
	policy: String,
	seed_value: int,
	prepared: bool,
	assist: bool = false
) -> String:
	var block: String = TribulationPrep.block_key(sim.state, content)
	if block != "":
		return block
	var loadout: Dictionary = {
		"use_pill": prepared,
		"use_talisman": prepared,
		"use_artifact": prepared,
	}
	var prep: Dictionary = TribulationPrep.build_prep(sim.state, loadout, assist)
	TribulationPrep.spend(sim.state, content, prep)
	var rng: SimRng = SimRng.new(seed_value)
	var trib: TribulationSim = TribulationSim.new(rng, content)
	trib.start(sim.state.realm_id, prep)
	var guard: int = 0
	while trib.state.outcome == "ongoing" and guard < 800:
		TribulationPolicy.act(trib, policy)
		trib.tick()
		guard += 1
	TribulationResolve.apply(sim.state, content, trib.state.outcome)
	return trib.state.outcome


static func cave_up(sim: GameSim, content: ContentDB) -> bool:
	if not CaveFlow.unlocked(sim.state, content):
		return false
	return sim.apply_command(SimCommand.new("start_build", {"building_id": "spirit_array"})).ok


static func sect_up(sim: GameSim, content: ContentDB) -> bool:
	if not SectFlow.unlocked(sim.state, content):
		return false
	if sim.state.sect_id == "":
		return sim.apply_command(SimCommand.new("join_sect", {"sect_id": "jade_furnace"})).ok
	if sim.state.sect_mission != "" or sim.state.sect_board.is_empty():
		return false
	var mission_id: String = str(sim.state.sect_board[0])
	return sim.apply_command(SimCommand.new("start_mission", {"mission_id": mission_id})).ok


static func realm_step(sim: GameSim, content: ContentDB, seed_value: int) -> bool:
	var acted: bool = false
	if not RealmFlow.unlocked(sim.state, content):
		acted = false
	elif not RealmFlow.active(sim.state):
		acted = sim.apply_command(SimCommand.new("realm_start", {"tier": 1, "seed": seed_value})).ok
	else:
		acted = _realm_phase(sim, content, seed_value)
	return acted


static func _realm_phase(sim: GameSim, content: ContentDB, seed_value: int) -> bool:
	var phase: String = str(sim.state.realm_run.get("phase", ""))
	if phase == "summary":
		return sim.apply_command(SimCommand.new("realm_close")).ok
	if phase == "offer":
		return _realm_pick(sim)
	return _realm_node(sim, content, seed_value)


static func _realm_pick(sim: GameSim) -> bool:
	var offers: Variant = sim.state.realm_run.get("offers", [])
	if typeof(offers) != TYPE_ARRAY or (offers as Array).is_empty():
		return false
	var relic_id: String = str((offers as Array)[0])
	return sim.apply_command(SimCommand.new("realm_pick", {"relic_id": relic_id})).ok


static func _realm_node(sim: GameSim, content: ContentDB, seed_value: int) -> bool:
	var node: Dictionary = RealmNodes.current(sim.state)
	var kind: String = str(node.get("kind", ""))
	var acted: bool = false
	if kind == "combat" or kind == "elite" or kind == "boss":
		sim.apply_command(SimCommand.new("realm_enter"))
		fight(sim, content, "auto", seed_value)
		acted = true
	elif kind == "rest":
		acted = sim.apply_command(SimCommand.new("realm_rest")).ok
	elif kind == "treasure":
		acted = sim.apply_command(SimCommand.new("realm_treasure")).ok
	elif kind == "event":
		acted = sim.apply_command(SimCommand.new("realm_event", {"choice": "insight"})).ok
	elif kind == "merchant":
		acted = sim.apply_command(SimCommand.new("realm_buy")).ok
		if not acted:
			acted = sim.apply_command(SimCommand.new("realm_abandon")).ok
	else:
		acted = sim.apply_command(SimCommand.new("realm_abandon")).ok
	return acted


static func equip_any(sim: GameSim) -> bool:
	if sim.state.owned_artifacts.is_empty():
		return false
	var row: Dictionary = sim.state.owned_artifacts[0]
	var uid: String = str(row.get("uid", ""))
	if uid == "":
		return false
	return sim.apply_command(SimCommand.new("equip_artifact", {"uid": uid})).ok


static func recover_death(sim: GameSim, content: ContentDB) -> void:
	if content.realm_order(sim.state.realm_id) >= content.realm_order("core_formation"):
		sim.apply_command(SimCommand.new("reincarnate"))
	else:
		sim.apply_command(SimCommand.new("karmic_return"))
	sim.apply_command(SimCommand.new("set_name", {"name": "Bot"}))
	sim.apply_command(SimCommand.new("choose_origin", {"origin_id": "orphan"}))
	sim.apply_command(SimCommand.new("begin_life"))
	force_mixed(sim)
	sim.apply_command(SimCommand.new("set_wander", {"enabled": true}))


static func force_mixed(sim: GameSim) -> void:
	if sim.state.root_tier != "mixed":
		sim.state.root_tier = "mixed"


static func _wanted_recipe(sim: GameSim) -> String:
	match sim.state.realm_id:
		"qi_condensation":
			if sim.state.foundation_pills <= 0:
				return "foundation_pill"
		"foundation":
			if sim.state.core_pills <= 0:
				return "core_pill"
		"core_formation":
			if sim.state.nascent_pills <= 0:
				return "nascent_pill"
	if count(sim, "qi_pill") < 2.0:
		return "qi_pill"
	return ""
