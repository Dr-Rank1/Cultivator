extends RefCounted

## Later stops of the capture tour: sheets, sect, duels, events, tribulation, realm.

const Stage: GDScript = preload("res://tests/ui_stage.gd")

var t: Node
var shell: Control
var s: GameState


func _init(tour: Node) -> void:
	t = tour
	shell = tour.get("shell")
	s = Game.sim.state


func want(id: String) -> bool:
	return t.call("_want", id)


func shot(id: String, wait: float = 0.7) -> void:
	await t.call("_shot", id, wait)


func calm() -> void:
	CeremonyDirector.main.clear()
	Feel.clear_toasts()


func run() -> void:
	await sheets(
		[
			"profile",
			"titles",
			"settings",
			"credits",
			"seclusion",
			"pills",
			"gifts",
			"earn",
			"wander",
			"item",
			"gear",
			"forge",
			"node",
			"regions",
			"building",
			"star",
			"mandates",
			"achievements",
			"heavens",
			"entry"
		]
	)
	if want("sect_"):
		Stage.send("join_sect", {"sect_id": "azure_sword"})
		s.contribution = 300.0
		calm()
		shell.call("go", "sect")
		for tab: String in ["board", "master", "shop"]:
			(shell.get("page") as Control).call("_set_tab", tab)
			await shot("sect_" + tab)
	if want("duel") or want("boss"):
		await duels()
	if want("event"):
		await event()
	if want("prep") or want("trial"):
		await trial()
	Stage.late(s, "nascent_soul")
	Stage.send("noop")
	calm()
	await sheets(["puppet", "rebirth"])
	if want("realm"):
		await realm()


func sheets(kinds: Array) -> void:
	for kind: String in kinds:
		if want("sheet_" + kind):
			shell.call("go", "cultivate")
			Nav.sheet(kind, Stage.sheet_arg(kind))
			await shot("sheet_" + kind)
			Nav.close_all()


func duels() -> void:
	var foes: Array[String] = WorldInfo.sparring(Game.content, s.realm_id)
	if want("duel"):
		shell.call("fight", foes[0])
		var c: CombatState = Game.combat.state
		for i: int in 25:
			Game.combat.tick()
		Game.send_combat("cast", {"technique_id": c.player.loadout[0]})
		c.player.resonance = 2
		c.player.last_element = "fire"
		c.enemy.hp = c.enemy.max_hp * 0.7
		await t.call("_wait", 0.4)
		c.enemy.hp -= c.enemy.max_hp * 0.2
		await shot("duel", 0.25)
		(shell.get("overlay") as Control).call("back")
		await shot("duel_pause")
		Nav.close()
		c.outcome = "victory"
		await t.call("_wait", 0.9)
		CeremonyDirector.main.skip()
		await shot("duel_won")
		calm()
		shell.call("fight_over")
	if want("boss"):
		shell.call("fight", "mist_sovereign")
		await shot("boss_intro", 0.8)
		await shot("boss", 2.0)
		shell.call("fight_over")


func event() -> void:
	shell.call("go", "adventure")
	shell.call("event", "mei_herbs", "res://data/events/mei_herbs.dialogue")
	var view: Control = shell.get("overlay")
	await t.call("_wait", 0.3)
	while not bool(view.get("_choosing")):
		view.call("back")
		await t.call("_wait", 0.1)
	await shot("event", 1.6)
	((view.get("_choices") as Control).get_child(0) as FeelButton).acted.emit()
	await shot("event_after", 1.6)
	shell.set("event_id", "")
	s.pending_fight = ""
	shell.call("close_overlay")


func trial() -> void:
	Stage.gate(s)
	shell.call("go", "cultivate")
	calm()
	if want("prep"):
		s.tribulation_insight = 5
		Nav.sheet("prep")
		await shot("prep")
		Nav.close_all()
		s.tribulation_insight = 0
	if not want("trial"):
		return
	Game.start_tribulation({})
	shell.call("trial")
	await t.call("_wait", 0.3)
	CeremonyDirector.main.skip()
	CeremonyDirector.main.finish()
	await t.call("_wait", 0.4)
	var sim: TribulationSim = Game.tribulation
	Game.combat_paused = true
	sim.state.struck_lanes = [0, 2]
	sim.state.telegraph_left = sim.state.window
	sim.state.guard_left[2] = sim.state.window
	await shot("trial_thunder")
	sim.state.act = 2
	sim.state.heart_index = 0
	await shot("trial_heart")
	sim.state.act = 3
	sim.state.absorb_tick = sim.absorb_beat() - 8
	await shot("trial_absorb")
	sim.state.outcome = "wounded"
	await t.call("_wait", 1.3)
	CeremonyDirector.main.skip()
	await shot("trial_over")
	calm()


func realm() -> void:
	shell.call("go", "realm")
	await shot("realm")
	Stage.send("realm_start", {"tier": 1, "seed": 42})
	var run: Dictionary = s.realm_run
	for i: int in 3:
		run["nodes"][i]["done"] = true
	run["index"] = 3
	run["nodes"][3] = {"kind": "combat", "enemy_id": "dust_jackal", "done": false}
	run["marks"] = 14.0
	run["hp_ratio"] = 0.7
	run["relics"] = ["leaf_edge", "root_guard"]
	shell.call("refresh")
	await shot("realm_map", 1.2)
	RealmNodes.finish_floor(s, Game.content, SimRng.new(2))
	shell.call("refresh")
	await shot("realm_offer")
	run["cleared"] = true
	run["phase"] = "summary"
	RealmFlow.settle(s, Game.content)
	shell.call("refresh")
	await shot("realm_done")
	s.realm_run = {}
