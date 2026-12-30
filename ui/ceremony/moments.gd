class_name Moments
extends RefCounted

## Turns sim events into ceremony specs.


static func on_event(event: SimEvent) -> void:
	var data: Dictionary = event.payload
	var state: GameState = Game.sim.state
	match event.kind:
		"breakthrough":
			Nav.celebrate(minor(state.realm_id, int(data.get("stage", 0))))
		"achievement":
			Nav.celebrate(achievement(str(data.get("id", ""))))
		"rank_up":
			Nav.celebrate(rank(data))
		"offline_applied":
			if bool(data.get("show", false)):
				Nav.welcome = data
		"seclusion_complete":
			Feel.toast(Ui.t("ui.seclusion_done"), "good")


static func minor(realm_id: String, stage: int) -> Dictionary:
	return {
		"kind": "minor",
		"title": Look.stage(realm_id, stage),
		"sub": Look.realm_name(realm_id),
		"glyph": "break",
	}


static func achievement(id: String) -> Dictionary:
	var row: Dictionary = Game.content.achievements.get(id, {})
	var spec: Dictionary = {
		"kind": "achievement",
		"title": Ui.t(str(row.get("name_key", "ui.achievements"))),
		"sub": Ui.t("ui.ach_earned"),
		"icon": "achievement",
	}
	if float(row.get("stones", 0)) > 0.0:
		spec["items"] = {"stones": float(row["stones"])}
	return spec


static func rank(data: Dictionary) -> Dictionary:
	var passed: Dictionary = data.get("passed", {})
	return {
		"kind": "rank",
		"title": Ui.t("ui.rank_n", Kit.num(float(data.get("to", 0)))),
		"sub": Ui.t("ui.rank_passed", Look.npc_name(passed)),
		"icon": "ranking",
		"from": int(data.get("from", 0)),
		"stats": [["ranking", Ui.t("ui.rankings"), data.get("from", 0), data.get("to", 0), "#%s"]],
	}


static func ascent(from_id: String, to_id: String) -> Dictionary:
	var gain: Dictionary = LifeInfo.ascent(Game.content, from_id, to_id)
	var last: bool = Game.content.next_realm_id(to_id) == ""
	return {
		"kind": "ascension" if last else "major",
		"title": Look.realm_name(to_id),
		"sub": Ui.t("ui.ascended" if last else "ui.broke_through"),
		"glyph": Look.realm(to_id, "glyph"),
		"stats":
		[
			["cultivate", Ui.t("ui.qi_rate"), gain["qi_from"], gain["qi_to"], "x%s"],
			["heart", Ui.t("stat.hp"), gain["hp_from"], gain["hp_to"], "%s"],
			["hourglass", Ui.t("ui.lifespan"), 0, gain["years"], Ui.t("ui.plus_years")],
		],
		"unlocks": LifeInfo.unlocks(Game.content, to_id),
	}


static func trial(from_id: String, insight_before: int) -> Dictionary:
	var state: GameState = Game.sim.state
	var outcome: String = Game.last_tribulation_outcome
	if outcome == "ascend":
		return ascent(from_id, state.realm_id)
	return setback(outcome, state.tribulation_insight - insight_before)


static func setback(outcome: String, insight: int) -> Dictionary:
	var hurt: bool = outcome == "wounded"
	return {
		"kind": "wounded",
		"title": Ui.t("ui.wounded" if hurt else "ui.tribulation_failed"),
		"sub": Ui.t("ui.wounded_body" if hurt else "ui.failed_body"),
		"glyph": "trial",
		"stats": [["insight", Ui.t("ui.prep_insight"), 0, insight, "+%s"]],
	}


static func intro(realm_id: String) -> Dictionary:
	var first: bool = realm_id == "body_tempering"
	return {
		"kind": "intro",
		"title": Ui.t("ui.awakening_rain" if first else "ui.tribulation"),
		"sub": Ui.t("ui.tribulation_hint"),
		"glyph": "trial",
	}


static func rebirth(data: Dictionary) -> Dictionary:
	var spec: Dictionary = {
		"kind": "rebirth",
		"title": Ui.t("ui.reborn"),
		"sub": Ui.t("ui.reborn_body"),
		"glyph": "rebirth",
		"done": func() -> void: Nav.call_shell("reset"),
	}
	if float(data.get("insight_gain", 0.0)) > 0.0:
		spec["stats"] = [["dao", Ui.t("ui.dao_insight"), 0, data["insight_gain"], "+%s"]]
	return spec


static func learned(tech_id: String) -> Dictionary:
	return {
		"kind": "technique",
		"title": Ui.t("ui.tech_learned"),
		"id": tech_id,
		"tier": Look.tier(tech_id),
	}


static func welcome(report: Dictionary) -> Dictionary:
	var items: Dictionary = {}
	if float(report.get("stones", 0.0)) >= 1.0:
		items["stones"] = floorf(float(report["stones"]))
	if float(report.get("insight", 0.0)) >= 1.0:
		items["insight"] = floorf(float(report["insight"]))
	var found: Dictionary = report.get("items", {})
	for id: String in found:
		if items.size() < 10 and float(found[id]) >= 1.0:
			items[id] = floorf(float(found[id]))
	var stats: Array = [
		["cultivate", Ui.t("ui.offline_qi"), 0, floorf(float(report.get("qi", 0.0))), "+%s"],
		[
			"hourglass",
			Ui.t("ui.offline_age"),
			0,
			snappedf(float(report.get("years", 0.0)), 0.1),
			"%s"
		],
	]
	var built: Array = report.get("built", [])
	if not built.is_empty():
		stats.append(["cave", Ui.t("ui.cave_finished"), 0, built.size(), "%s"])
	if int(report.get("gear", 0)) > 0:
		stats.append(["weapon", Ui.t("ui.artifacts"), 0, report["gear"], "+%s"])
	var errands: int = SpiritPuppet.report(Game.sim.state)
	if errands > 0:
		stats.append(["puppet", Ui.t("ui.puppet"), 0, errands, "%s"])
	return {
		"kind": "welcome",
		"title": Ui.t("ui.welcome"),
		"sub": Ui.t("ui.away_for", Look.time(float(report.get("seconds", 0.0)))),
		"items": items,
		"stats": stats,
		"tier": "spirit",
		"action": Ui.t("ui.collect"),
	}


static func duel(outcome: String, loot: Dictionary, done: Callable, foe: String = "") -> Dictionary:
	if outcome == "victory":
		var items: Dictionary = LifeInfo.loot_items(loot)
		return {
			"kind": "victory",
			"title": Ui.t("ui.victory"),
			"foe": foe,
			"sub":
			Ui.t("ui.won_over", Ui.t("enemy." + foe)) if items.is_empty() and foe != "" else "",
			"items": items,
			"tier": Look.best_tier(items),
			"done": done,
		}
	return {
		"kind": "defeat",
		"title": Ui.t("ui.fled" if outcome == "fled" else "ui.defeat"),
		"sub": Ui.t("ui.fled_body" if outcome == "fled" else "ui.defeat_body"),
		"done": done,
	}
