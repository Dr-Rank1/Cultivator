class_name Claims
extends RefCounted

## Everything claimable right now. Red dots read only from here.

const GROUPS: Dictionary = {
	"gifts": "cultivate",
	"garden": "cave",
	"escort": "sect",
	"learn": "sect",
	"mandates": "dao",
	"chest": "dao",
	"codex": "dao",
}


## Rows of {group, id, step}. Each id appears once per group.
static func open(state: GameState, content: ContentDB, only: String = "") -> Array[Dictionary]:
	var rows: Array[Dictionary] = []
	if not state.life_started or state.dead:
		return rows
	if only in ["", "gifts"]:
		for gift: Dictionary in Honors.gifts(content):
			if Honors.gift_status(state, content, gift) == "ready":
				rows.append(_row("gifts", str(gift["id"])))
	if only in ["", "mandates"]:
		for id: Variant in state.mandates.get("ids", []):
			if bool(Mandates.progress(state, content, str(id))["ready"]):
				rows.append(_row("mandates", str(id)))
	if only in ["", "chest"] and Honors.chest_ready(state, content):
		rows.append(_row("chest", "chest"))
	if only in ["", "codex"]:
		for category: String in Codex.categories(content):
			var have: int = Codex.count(state, content, category)
			for step: Variant in Codex.steps(content):
				if Codex.status(state, content, category, int(step), have) == "ready":
					rows.append(_row("codex", category, int(step)))
	if only in ["", "garden"]:
		for i: int in state.garden_plots.size():
			var plot: Dictionary = state.garden_plots[i]
			if str(plot.get("herb", "")) != "" and float(plot.get("left_s", 0.0)) <= 0.0:
				rows.append(_row("garden", str(i), i))
	if only in ["", "escort"] and escort_ready(state, content):
		rows.append(_row("escort", state.sect_mission))
	if only in ["", "learn"]:
		for tech_id: String in learnable(state, content):
			rows.append(_row("learn", tech_id))
	return rows


static func escort_ready(state: GameState, content: ContentDB) -> bool:
	var row: Dictionary = SectMissions.record(content, state.sect_mission)
	return str(row.get("kind", "")) == "escort" and state.sect_mission_left_s <= 0.0


static func learnable(state: GameState, content: ContentDB) -> Array[String]:
	var ids: Array[String] = []
	if state.sect_id == "":
		return ids
	for tech_id: String in content.techniques:
		var tech: Dictionary = content.techniques[tech_id]
		if (
			str(tech.get("sect_id", "")) == state.sect_id
			and not state.known_techniques.has(tech_id)
			and state.sect_rank >= int(tech.get("rank_needed", 0))
			and state.contribution + 0.0001 >= float(tech.get("learn_cost", 0.0))
		):
			ids.append(tech_id)
	return ids


## Dot counts per tab and per group.
static func dots(state: GameState, content: ContentDB) -> Dictionary:
	var counts: Dictionary = {}
	for row: Dictionary in open(state, content):
		var group: String = row["group"]
		counts[group] = int(counts.get(group, 0)) + 1
		counts[GROUPS[group]] = int(counts.get(GROUPS[group], 0)) + 1
	if state.life_started and CultivationMath.breakthrough_block_key(state, content) == "":
		counts["cultivate"] = int(counts.get("cultivate", 0)) + 1
	return counts


## Takes every free reward in a group, or in all groups. Never spends contribution.
static func claim_all(state: GameState, content: ContentDB, only: String = "") -> SimResult:
	var items: Dictionary = {}
	var taken: int = 0
	for group: String in GROUPS:
		if group == "learn" or (only != "" and only != group):
			continue
		for row: Dictionary in open(state, content, group):
			var got: Dictionary = _take(state, content, row)
			taken += 1
			for item_id: String in got:
				items[item_id] = float(items.get(item_id, 0.0)) + float(got[item_id])
	if taken == 0:
		return SimResult.fail("error.not_ready")
	return SimResult.success_data({"items": items, "count": taken})


static func _take(state: GameState, content: ContentDB, row: Dictionary) -> Dictionary:
	var id: String = row["id"]
	var got: Dictionary = {}
	match str(row["group"]):
		"gifts":
			got = Honors.claim_gift(state, content, id).data.get("items", {})
		"mandates":
			Mandates.claim(state, content, id)
			got = {"stones": float(content.mandates[id].get("stones", 0))}
		"chest":
			got = Honors.claim_chest(state, content).data.get("items", {})
		"codex":
			got = Codex.claim(state, content, id, int(row["step"])).data.get("items", {})
		"garden":
			var herb: String = str(state.garden_plots[int(row["step"])].get("herb", ""))
			var before: float = ItemBag.count(state, herb)
			CaveFlow.harvest_plot(state, content, int(row["step"]))
			got = {herb: ItemBag.count(state, herb) - before}
		"escort":
			var held: float = state.contribution
			SectFlow.claim_mission(state, content)
			got = {"contribution": state.contribution - held}
	return got


static func _row(group: String, id: String, step: int = 0) -> Dictionary:
	return {"group": group, "id": id, "step": step}
