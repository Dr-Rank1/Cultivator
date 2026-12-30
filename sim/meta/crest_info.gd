class_name CrestInfo
extends RefCounted

## Read-only summaries shown at the top of lists and sheets.


## The element that overcomes this foe.
static func weakness(content: ContentDB, enemy_id: String) -> String:
	var element: String = str((content.enemies.get(enemy_id, {}) as Dictionary).get("element", ""))
	for other: String in CombatMath.OVERCOMES:
		if CombatInfo.overcomes(other, element):
			return other
	return ""


static func foe_stats(content: ContentDB, enemy_id: String) -> Dictionary:
	var row: Dictionary = content.enemies.get(enemy_id, {})
	return {"hp": float(row.get("hp", 0.0)), "atk": float(row.get("atk", 0.0))}


## Elements covered by a loadout, in generating order.
static func elements(content: ContentDB, techs: Array[String]) -> Array[String]:
	var have: Dictionary = {}
	for id: String in techs:
		have[CombatInfo.element(content, id)] = true
	var out: Array[String] = []
	for element: String in CombatMath.ELEMENTS:
		if have.has(element):
			out.append(element)
	return out


## The highest resonance a loadout can build.
static func best_chain(content: ContentDB, techs: Array[String]) -> int:
	var have: Array[String] = elements(content, techs)
	var best: int = 0
	for first: String in have:
		var at: String = first
		var stacks: int = 0
		for _i: int in content.combat_int("resonance_max_stacks", 4):
			var next: String = str(CombatMath.GENERATES[at])
			if not have.has(next):
				break
			stacks = CombatMath.next_resonance(at, stacks, next, content)
			at = next
		best = maxi(best, stacks)
	return best


static func titles_earned(state: GameState, content: ContentDB) -> int:
	var n: int = 0
	for title: Dictionary in Honors.titles(content):
		if Honors.earned(state, title):
			n += 1
	return n


## The first achievement still open, or "".
static func next_feat(state: GameState, content: ContentDB) -> String:
	for id: String in content.achievements:
		if not bool(state.achievements.get(id, false)):
			return id
	return ""


static func carried(state: GameState, content: ContentDB) -> float:
	var total: float = 0.0
	for id: String in BagInfo.usable(state, content):
		total += floorf(ItemBag.count(state, id))
	return total


## The technique the sect master offers first: one that can be learned now, else the next.
static func lesson(state: GameState, content: ContentDB) -> String:
	var open: Array[String] = Claims.learnable(state, content)
	if not open.is_empty():
		return open[0]
	for id: String in HallInfo.of_sect(state, content.techniques):
		if not state.known_techniques.has(id):
			return id
	return ""


## "work", "rest", "spent" when lifespan is at the reserve, or "idle" with nothing to do there.
static func puppet_state(state: GameState, content: ContentDB) -> String:
	var row: Dictionary = SpiritPuppet.order(state)
	var kind: String = str(row["order"])
	if kind == "rest":
		return "rest"
	var cost: float = WorldMath.years_cost(content, kind)
	if WorldMath.remaining_years(state) - cost < float(row["reserve"]):
		return "spent"
	for id: String in WorldInfo.nodes(content, str(row["region"])):
		if str(WorldMath.node_record(content, id).get("kind", "")) == kind:
			return "work"
	return "idle"


static func realm_floors(content: ContentDB) -> Vector2i:
	return Vector2i(
		int(content.secret_tuning.get("floors_min", 8)),
		int(content.secret_tuning.get("floors_max", 12))
	)


static func floors_done(state: GameState) -> int:
	if bool(state.realm_run.get("cleared", false)):
		return int(state.realm_run.get("floors", 0))
	return RealmInfo.index(state)
