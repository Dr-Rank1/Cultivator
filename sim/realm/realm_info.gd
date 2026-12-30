class_name RealmInfo
extends RefCounted

## Read-only answers for the Secret Realm screen.

const TIERS: Array[int] = [1, 2, 3]
const FIELDS: Dictionary = {
	"atk": "atk_mult",
	"hp": "hp_mult",
	"cooldown": "cooldown_mult",
	"taken": "taken_mult",
	"heal": "heal_frac",
}


static func tier_open(state: GameState, tier: int) -> bool:
	return tier <= 1 or state.realm_tier_cleared >= tier - 1


static func best_tier(state: GameState) -> int:
	return clampi(state.realm_tier_cleared + 1, 1, TIERS.size())


static func phase(state: GameState) -> String:
	return str(state.realm_run.get("phase", ""))


static func kind(state: GameState) -> String:
	return str(RealmNodes.current(state).get("kind", ""))


static func is_fight(floor_kind: String) -> bool:
	return floor_kind in ["combat", "elite", "boss"]


static func floors(state: GameState) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for row: Dictionary in state.realm_run.get("nodes", []):
		out.append(row)
	return out


static func index(state: GameState) -> int:
	return int(state.realm_run.get("index", 0))


static func offers(state: GameState) -> Array[String]:
	var out: Array[String] = []
	for id: Variant in state.realm_run.get("offers", []):
		out.append(str(id))
	return out


## Each stat a relic moves, as a signed fraction.
static func relic(content: ContentDB, id: String) -> Dictionary:
	var row: Dictionary = content.relics.get(id, {})
	var raw: Dictionary = {}
	for stat: String in FIELDS:
		raw[stat] = float(row.get(FIELDS[stat], 0.0 if stat == "heal" else 1.0))
	return _deltas(raw)


static func totals(state: GameState, content: ContentDB) -> Dictionary:
	return _deltas(RelicStack.totals(state, content))


static func _deltas(raw: Dictionary) -> Dictionary:
	var out: Dictionary = {}
	for stat: String in FIELDS:
		var moved: float = float(raw[stat]) - (0.0 if stat == "heal" else 1.0)
		if absf(moved) > 0.001:
			out[stat] = moved
	return out


static func good(stat: String, moved: float) -> bool:
	return moved < 0.0 if stat in ["cooldown", "taken"] else moved > 0.0


static func matches_root(state: GameState, content: ContentDB, id: String) -> bool:
	return str(content.relics.get(id, {}).get("element", "")) == state.root_primary


static func price(content: ContentDB) -> float:
	return float(content.secret_tuning.get("merchant_cost", 8))


static func payout(content: ContentDB) -> Dictionary:
	var t: Dictionary = content.secret_tuning
	return {
		"stones": float(t.get("clear_stones", 18)),
		"insight": float(t.get("clear_insight", 8)),
		"dao_insight": float(t.get("clear_dao", 4)),
		"spirit_ore": float(t.get("clear_ore", 2)),
	}
