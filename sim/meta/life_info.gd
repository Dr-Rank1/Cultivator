class_name LifeInfo
extends RefCounted

## Read-only answers the screens need, so no rule lives in UI code.


## Error key for a sealed feature, or "" when open.
static func lock_key(state: GameState, content: ContentDB, feature: String) -> String:
	var key: String = ""
	match feature:
		"cave":
			key = "" if CaveFlow.unlocked(state, content) else "ui.cave_locked"
		"sect":
			key = "" if SectFlow.unlocked(state, content) else "ui.sect_locked"
		"alchemy":
			key = "" if AlchemyMath.unlocked(state, content) else "ui.alchemy_locked"
		"realm":
			key = "" if RealmFlow.unlocked(state, content) else "ui.secret_locked"
		"puppet":
			key = "" if SpiritPuppet.unlocked(state, content) else "error.puppet_locked"
		"rebirth":
			key = "" if Reincarnation.unlocked(state, content) else "error.reincarnate_locked"
		"seclusion":
			if CultivationMath.seclusion_block_key(state, content) == "ui.seclusion_locked":
				key = "ui.seclusion_locked"
	return key


static func life_left(state: GameState) -> float:
	if state.lifespan_years <= 0.0:
		return 0.0
	return clampf(1.0 - state.age_years / state.lifespan_years, 0.0, 1.0)


static func low_life(state: GameState, content: ContentDB) -> bool:
	return life_left(state) <= float(content.honors.get("low_life", 0.2))


static func qi_ratio(state: GameState, content: ContentDB) -> float:
	var cost: float = CultivationMath.stage_cost(state, content)
	return 1.0 if cost <= 0.0 else clampf(state.qi / cost, 0.0, 1.0)


## "break", "trial", "blocked", or "meditate".
static func home_action(state: GameState, content: ContentDB) -> String:
	var block: String = CultivationMath.breakthrough_block_key(state, content)
	if block == "":
		return "trial" if CultivationMath.at_major_gate(state, content) else "break"
	return "meditate" if block == "ui.break_need_qi" else "blocked"


static func gate_pill(state: GameState, content: ContentDB) -> String:
	return str((content.honors.get("gates", {}) as Dictionary).get(state.realm_id, ""))


static func unlocks(content: ContentDB, realm_id: String) -> Array:
	return (content.honors.get("unlocks", {}) as Dictionary).get(realm_id, [])


## What a major breakthrough from one realm to the next adds.
static func ascent(content: ContentDB, from_id: String, to_id: String) -> Dictionary:
	var before: float = CombatMath.realm_stat_mult(from_id, content)
	var after: float = CombatMath.realm_stat_mult(to_id, content)
	return {
		"qi_from": content.realm_qi_mult(from_id),
		"qi_to": content.realm_qi_mult(to_id),
		"hp_from": content.combat_float("player_hp", 120.0) * before,
		"hp_to": content.combat_float("player_hp", 120.0) * after,
		"years": content.lifespan_add(to_id),
	}


static func seclusion_choices(state: GameState, content: ContentDB, hours: Array) -> Array[float]:
	var out: Array[float] = []
	var cap: float = CultivationMath.seclusion_cap_seconds(state, content)
	for h: Variant in hours:
		if float(h) * 3600.0 <= cap:
			out.append(float(h) * 3600.0)
	return out


## Qi gained and years spent over a stretch of seclusion.
static func seclusion_preview(state: GameState, content: ContentDB, seconds: float) -> Dictionary:
	var rate: float = (
		CultivationMath.qi_per_second(state, content)
		* content.tuning_float("seclusion_qi_mult", 1.35)
	)
	var months: float = CultivationMath.age_months_per_second(state, content, "seclusion")
	return {"qi": rate * seconds, "years": months * seconds / 12.0}


static func origin_open(state: GameState, origin_id: String) -> bool:
	return origin_id not in ["wanderer", "hermit"] or state.unlocked_origins.has(origin_id)


static func heal_item(state: GameState, content: ContentDB) -> String:
	for item_id: String in state.inventory:
		if str((content.items.get(item_id, {}) as Dictionary).get("use", "")) == "heal":
			return item_id
	return ""


static func is_secret_mat(content: ContentDB, item_id: String) -> bool:
	var secret: Dictionary = content.drops.get("secret", {})
	return (secret.get("materials", []) as Array).has(item_id)


## Folds a loot result into {item_id: amount}. Artifacts keep their id.
static func loot_items(data: Dictionary) -> Dictionary:
	var out: Dictionary = (data.get("items", {}) as Dictionary).duplicate()
	var item_id: String = str(data.get("item", ""))
	if item_id != "" and float(data.get("amount", 0.0)) > 0.0:
		out[item_id] = float(out.get(item_id, 0.0)) + float(data["amount"])
	if float(data.get("stones", 0.0)) > 0.0:
		out["stones"] = float(out.get("stones", 0.0)) + float(data["stones"])
	for row: Dictionary in data.get("bonus", []):
		if str(row.get("kind", "")) != "technique":
			var id: String = str(row.get("id", ""))
			out[id] = float(out.get(id, 0.0)) + 1.0
	return out


static func loot_taught(data: Dictionary) -> Array[String]:
	var out: Array[String] = []
	for row: Dictionary in data.get("bonus", []):
		if str(row.get("kind", "")) == "technique":
			out.append(str(row.get("id", "")))
	return out
