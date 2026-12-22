class_name DebugJump
extends RefCounted

## Debug realm gates. No-ops outside debug builds.


static func rain(sim: GameSim, content: ContentDB) -> void:
	if not OS.is_debug_build() or sim == null or not sim.state.life_started:
		return
	sim.state.realm_id = "body_tempering"
	sim.state.stage_index = content.stage_count("body_tempering")
	sim.state.qi = content.gate_qi("body_tempering")
	sim.state.injured = false


static func foundation(sim: GameSim, content: ContentDB) -> void:
	if not OS.is_debug_build() or sim == null or not sim.state.life_started:
		return
	sim.state.realm_id = "qi_condensation"
	sim.state.stage_index = content.stage_count("qi_condensation")
	sim.state.qi = content.gate_qi("qi_condensation")
	ItemBag.add(sim.state, content, "foundation_pill", 1.0)
	sim.state.insight = maxf(sim.state.insight, 40.0)
	ItemBag.add(sim.state, content, "talisman", 1.0)
	sim.state.alchemy_unlocked = true
	sim.state.injured = false
	sim.state.lifespan_years = maxf(
		sim.state.lifespan_years,
		(
			content.tuning_float("lifespan_start_years", 80.0)
			+ content.lifespan_add("body_tempering")
			+ content.lifespan_add("qi_condensation")
		)
	)


static func core(sim: GameSim, content: ContentDB) -> void:
	if not OS.is_debug_build() or sim == null or not sim.state.life_started:
		return
	foundation(sim, content)
	sim.state.realm_id = "foundation"
	sim.state.stage_index = content.stage_count("foundation")
	sim.state.qi = content.gate_qi("foundation")
	ItemBag.add(sim.state, content, "core_pill", 1.0)
	sim.state.insight = maxf(sim.state.insight, 80.0)
	sim.state.lifespan_years = maxf(
		sim.state.lifespan_years, sim.state.lifespan_years + content.lifespan_add("foundation")
	)
	sim.state.realm_id = "core_formation"
	sim.state.stage_index = 0
	sim.state.qi = 0.0
