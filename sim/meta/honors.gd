class_name Honors
extends RefCounted

## Gifts, titles, the mandate chest, and the commands for every reward system.

const COMMANDS: Array[String] = [
	"gift_claim",
	"codex_claim",
	"chest_claim",
	"claim_all",
	"title_set",
	"harvest_all",
	"equip_best"
]


static func owns(kind: String) -> bool:
	return COMMANDS.has(kind)


static func handle(state: GameState, content: ContentDB, command: SimCommand) -> SimResult:
	var id: String = str(command.payload.get("id", ""))
	var result: SimResult = SimResult.fail("error.unknown_command")
	match command.kind:
		"gift_claim":
			result = claim_gift(state, content, id)
		"codex_claim":
			result = Codex.claim(state, content, id, int(command.payload.get("step", 0)))
		"chest_claim":
			result = claim_chest(state, content)
		"claim_all":
			result = Claims.claim_all(state, content, id)
		"title_set":
			result = wear(state, content, id)
		"harvest_all":
			result = Claims.claim_all(state, content, "garden")
		"equip_best":
			result = GearAdvice.equip_best(state, content)
	return result


static func part(state: GameState, key: String) -> Dictionary:
	if typeof(state.honors.get(key, null)) != TYPE_DICTIONARY:
		state.honors[key] = {}
	return state.honors[key]


## Records discoveries and reports a climb on the ladder.
static func observe(state: GameState, content: ContentDB, events: EventLog) -> void:
	if not state.life_started:
		return
	Codex.record(state, content)
	var rank: int = Rankings.rank(state, content)
	var best: int = int(state.journey.get("rank", 0))
	if best == 0:
		state.journey["rank"] = rank
	elif rank < best:
		state.journey["rank"] = rank
		events.push(
			SimEvent.new(
				"rank_up", {"from": best, "to": rank, "passed": Rankings.npc(content, rank + 1)}
			)
		)


## Fixed rewards are never lost to a full bag.
static func grant(state: GameState, items: Dictionary) -> SimResult:
	for item_id: String in items:
		LootRoll.grant(state, item_id, float(items[item_id]))
	return SimResult.success_data({"items": items.duplicate()})


static func gifts(content: ContentDB) -> Array:
	return content.honors.get("gifts", [])


## "claimed", "ready", or "locked".
static func gift_status(state: GameState, content: ContentDB, gift: Dictionary) -> String:
	var id: String = str(gift.get("id", ""))
	if part(state, "gifts").has(id):
		return "claimed"
	var here: int = content.realm_order(state.realm_id)
	var need: int = content.realm_order(id)
	if here > need or (here == need and state.stage_index >= int(gift.get("stage", 0))):
		return "ready"
	return "locked"


static func claim_gift(state: GameState, content: ContentDB, id: String) -> SimResult:
	for gift: Dictionary in gifts(content):
		if str(gift["id"]) == id and gift_status(state, content, gift) == "ready":
			part(state, "gifts")[id] = true
			return grant(state, gift["items"])
	return SimResult.fail("error.not_ready")


static func chest(content: ContentDB) -> Dictionary:
	return content.honors.get("mandate_chest", {})


static func chest_marks(state: GameState) -> int:
	return int(state.honors.get("marks", 0))


static func chest_ready(state: GameState, content: ContentDB) -> bool:
	return chest_marks(state) >= int(chest(content).get("need", 9))


static func claim_chest(state: GameState, content: ContentDB) -> SimResult:
	if not chest_ready(state, content):
		return SimResult.fail("error.not_ready")
	state.honors["marks"] = chest_marks(state) - int(chest(content)["need"])
	return grant(state, chest(content)["items"])


static func titles(content: ContentDB) -> Array:
	return content.honors.get("titles", [])


static func earned(state: GameState, title: Dictionary) -> bool:
	var need: String = str(title.get("achievement", ""))
	return need == "" or bool(state.achievements.get(need, false))


static func worn(state: GameState, content: ContentDB) -> Dictionary:
	var id: String = str(state.honors.get("title", ""))
	for title: Dictionary in titles(content):
		if str(title["id"]) == id:
			return title
	return titles(content)[0] if not titles(content).is_empty() else {}


static func wear(state: GameState, content: ContentDB, id: String) -> SimResult:
	for title: Dictionary in titles(content):
		if str(title["id"]) == id and earned(state, title):
			state.honors["title"] = id
			return SimResult.success()
	return SimResult.fail("error.title_locked")


static func migrate_v6(payload: Dictionary) -> Dictionary:
	var next: Dictionary = payload.duplicate(true)
	next["save_version"] = 7
	var mandates: Variant = next.get("mandates", {})
	var claimed: Variant = {}
	if typeof(mandates) == TYPE_DICTIONARY:
		claimed = (mandates as Dictionary).get("claimed", {})
	var marks: int = (claimed as Dictionary).size() if typeof(claimed) == TYPE_DICTIONARY else 0
	next["honors"] = {"marks": marks}
	return next
