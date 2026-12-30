extends RefCounted

## Staged game states shared by UI tests and the capture tour.


static func send(kind: String, payload: Dictionary = {}) -> SimResult:
	return Game.send(SimCommand.new(kind, payload))


static func begin() -> GameState:
	send("choose_origin", {"origin_id": "orphan"})
	send("set_name", {"name": "Wen Lan"})
	send("begin_life")
	return Game.sim.state


static func quiet(s: GameState) -> void:
	send("tutorial_skip")
	for hint: Dictionary in Game.content.tutorial_hints:
		s.hints_seen[str(hint["id"])] = true


static func mid(s: GameState) -> void:
	var db: ContentDB = Game.content
	quiet(s)
	s.realm_id = "foundation"
	s.stage_index = 2
	s.age_years = 40.0
	s.lifespan_years = 300.0
	s.stones = 2400.0
	s.insight = 36.0
	s.dao_insight = 30.0
	Loadout.grant_realm(s, db)
	s.qi = Game.sim.stage_cost() * 0.62
	s.region_progress["misty_woods"] = 12
	s.region_progress["azure_peaks"] = 8
	s.region_progress["blackwind_canyon"] = 3
	for id: String in ["herbs", "cloudmoss", "beast_core", "heal_pill", "qi_pill", "talisman"]:
		ItemBag.add(s, db, id, 8.0)
	for id: String in ["iron_ore", "spirit_ore", "refine_stone", "fox_brush", "star_sand"]:
		ItemBag.add(s, db, id, 3.0)
	var rng: SimRng = SimRng.new(5)
	var n: int = 0
	for id: String in db.artifacts:
		n += 1
		if n % 6 == 0:
			ArtifactFlow.grant(s, db, id, rng)
	if not s.owned_artifacts.is_empty():
		ArtifactFlow.equip(s, db, str(s.owned_artifacts[0]["uid"]))
	n = 0
	for id: String in db.enemies:
		n += 1
		if n < 22:
			s.bestiary[id] = true
	Honors.part(s, "gifts")["body_tempering"] = true
	Honors.part(s, "gifts")["qi_condensation"] = true
	s.cave_ranks = {"spirit_array": 2, "alchemy_furnace": 1, "herb_garden": 1}
	send("claim_all", {"id": "codex"})
	send("noop")
	s.stones = 2400.0


static func late(s: GameState, realm: String = "core_formation") -> void:
	s.realm_id = realm
	s.stage_index = 1
	Loadout.grant_realm(s, Game.content)
	s.qi = Game.sim.stage_cost() * 0.5


static func gate(s: GameState) -> void:
	s.stage_index = Game.content.stage_count(s.realm_id)
	s.qi = Game.content.gate_qi(s.realm_id)
	s.insight = maxf(s.insight, 500.0)
	ItemBag.add(s, Game.content, "core_pill", 1.0)


static func sheet_arg(kind: String) -> String:
	var s: GameState = Game.sim.state
	var db: ContentDB = Game.content
	var cat: String = str(Codex.categories(db)[0])
	var args: Dictionary = {
		"earn": "stones",
		"item": "heal_pill",
		"gear": str(s.owned_artifacts[1]["uid"]),
		"forge": str(s.owned_artifacts[0]["uid"]),
		"node": "woods_fox",
		"building": "herb_garden",
		"star": "qi_1",
		"entry": "%s:%s" % [cat, Codex.entries(db, cat)[0]],
	}
	return str(args.get(kind, ""))


static func ceremonies() -> Dictionary:
	var out: Dictionary = {
		"minor": Moments.minor("foundation", 3),
		"major": Moments.ascent("qi_condensation", "foundation"),
		"ascension": Moments.ascent("core_formation", "nascent_soul"),
	}
	var sample: Dictionary = {
		"mortal": "herbs",
		"spirit": "heal_pill",
		"earth": "beast_core",
		"heaven": "star_sand",
		"immortal": "star_sand",
	}
	for tier: String in sample:
		out["loot_" + tier] = {
			"kind": "loot", "title": Ui.t("ui.found"), "tier": tier, "items": {sample[tier]: 1}
		}
	var reborn: Dictionary = Moments.rebirth({"insight_gain": 40})
	reborn.erase("done")
	var win: Dictionary = Moments.duel(
		"victory", {"item": "beast_core", "amount": 2, "stones": 30}, Callable()
	)
	var loss: Dictionary = Moments.duel("defeat", {}, Callable())
	win.erase("done")
	loss.erase("done")
	(
		out
		. merge(
			{
				"chest":
				{
					"kind": "chest",
					"title": Ui.t("ui.found"),
					"items": {"stones": 200, "insight": 5}
				},
				"technique": Moments.learned("mist_needle"),
				"welcome":
				Moments.welcome(
					{
						"seconds": 7200,
						"qi": 5400,
						"years": 1.2,
						"stones": 30,
						"items": {"herbs": 12}
					}
				),
				"rebirth": reborn,
				"achievement": Moments.achievement(str(Game.content.achievements.keys()[0])),
				"rank": Moments.rank({"from": 80, "to": 74, "passed": {"name": "Gu Han"}}),
				"intro": Moments.intro("foundation"),
				"wounded": Moments.setback("wounded", 3),
				"victory": win,
				"defeat": loss,
			}
		)
	)
	return out
