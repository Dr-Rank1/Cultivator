class_name GameSession
extends RefCounted

## Save import, fresh start, and mandate day refresh for the Game autoload.

static var welcome: Dictionary = {}


static func import_save(text: String) -> bool:
	var loaded: Variant = Save.import_text(text)
	if loaded == null or Game.sim == null:
		return false
	Game.sim.load_state(loaded)
	DaoTree.apply(Game.sim.state, Game.content)
	Save.write_state(Game.snapshot())
	return true


static func begin_fresh() -> void:
	var clock: Game.SystemClock = Game.SystemClock.new()
	var rng: SimRng = SimRng.new(int(Time.get_unix_time_from_system()))
	Game.sim = GameSim.new(rng, clock, Game.content)
	Game.sim.prepare_new_life()
	Game.did_load_save = false
	welcome = {}
	Game.combat = null
	Game.tribulation = null


static func refresh_mandates() -> void:
	if Game.sim == null:
		return
	var zone: Dictionary = Time.get_time_zone_from_system()
	Game.sim.apply_command(SimCommand.new("mandate_refresh", {"tz": int(zone.get("bias", 0)) * 60}))
