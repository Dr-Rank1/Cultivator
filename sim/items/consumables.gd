class_name Consumables
extends RefCounted

## Talismans, incense, timed buffs, brewed quality, and selling.


static func usable(content: ContentDB, item_id: String) -> bool:
	var item: Dictionary = content.items.get(item_id, {})
	var kind: String = str(item.get("kind", ""))
	if kind == "pill":
		return str(item.get("use", "")) != "gate"
	return kind == "incense" or str(item.get("use", "")) == "seek"


static func use(state: GameState, content: ContentDB, item_id: String) -> SimResult:
	var item: Dictionary = content.items.get(item_id, {})
	if not usable(content, item_id):
		return SimResult.fail("error.not_usable")
	if not ItemBag.remove(state, item_id, 1.0):
		return SimResult.fail("ui.need_pill")
	var power: float = float(item.get("power", 0.0))
	match str(item.get("use", "")):
		"seek":
			state.journey["seek"] = int(power)
		"cleanse":
			state.toxicity = maxf(state.toxicity - power, 0.0)
		var stat:
			var buffs: Dictionary = JourneyPersist.part(state, "buffs")
			buffs[stat] = {"id": item_id, "power": power, "left": float(item.get("seconds", 600.0))}
	return SimResult.success_data({"item_id": item_id})


static func tick(state: GameState, seconds: float) -> void:
	if not state.journey.has("buffs"):
		return
	var buffs: Dictionary = JourneyPersist.part(state, "buffs")
	for stat: String in buffs.keys():
		var buff: Dictionary = buffs[stat]
		buff["left"] = float(buff.get("left", 0.0)) - seconds
		if float(buff["left"]) <= 0.0:
			buffs.erase(stat)


static func add_mods(stack: ModifierStack, state: GameState) -> void:
	if not state.journey.has("buffs"):
		return
	var buffs: Dictionary = JourneyPersist.part(state, "buffs")
	for stat: String in buffs.keys():
		var buff: Dictionary = buffs[stat]
		stack.add_mod(
			"incense.%s" % str(buff.get("id", "")),
			stat,
			"mult",
			1.0 + float(buff.get("power", 0.0))
		)


## Spends one charge of a Seek Talisman. Returns the extra drop rolls.
static func take_seek(state: GameState) -> int:
	var left: int = int(state.journey.get("seek", 0))
	if left <= 0:
		return 0
	state.journey["seek"] = left - 1
	return 1


## The consumable offered in a duel: the strongest heal, else a combat talisman.
static func quick_item(state: GameState, content: ContentDB) -> String:
	var best: String = ""
	var best_score: float = -1.0
	for item_id: String in state.inventory.keys():
		if ItemBag.count(state, item_id) < 1.0:
			continue
		var item: Dictionary = content.items.get(item_id, {})
		var kind: String = str(item.get("use", ""))
		var score: float = -1.0
		if kind == "heal":
			score = 10.0 + float(item.get("power", 0.0))
		elif kind == "shield" or kind == "swift":
			score = float(item.get("power", 0.0))
		if score > best_score:
			best = item_id
			best_score = score
	return best


static func use_in_combat(
	state: GameState, content: ContentDB, rng: SimRng, combat: CombatSim, item_id: String
) -> SimResult:
	if combat == null or combat.state.outcome != "ongoing":
		return SimResult.fail("error.unknown_command")
	var item: Dictionary = content.items.get(item_id, {})
	var player: CombatActor = combat.state.player
	var power: float = float(item.get("power", 0.0))
	var kind: String = str(item.get("use", ""))
	var result: SimResult = SimResult.fail("error.not_usable")
	if kind == "heal":
		result = AlchemyFlow.use_pill(state, content, rng, item_id)
		if result.ok:
			player.hp = minf(
				player.max_hp, player.hp + player.max_hp * float(result.data["predicted"])
			)
	elif kind == "shield" or kind == "swift":
		result = SimResult.fail("ui.need_pill")
		if ItemBag.remove(state, item_id, 1.0):
			result = SimResult.success()
			if kind == "shield":
				player.shield += player.max_hp * power
			else:
				player.cooldowns.clear()
				player.qi = minf(player.max_qi, player.qi + player.max_qi * power)
	return result


## Averages the quality of a fresh brew into the stack already held.
static func record_quality(
	state: GameState, content: ContentDB, item_id: String, quality: String
) -> void:
	if quality == "":
		return
	var table: Dictionary = JourneyPersist.part(state, "quality")
	var have: float = ItemBag.count(state, item_id)
	var old: float = float(table.get(item_id, 1.0))
	table[item_id] = (old * have + AlchemyMath.quality_mult(quality, content)) / (have + 1.0)


static func quality_mult(state: GameState, content: ContentDB, item: Dictionary) -> float:
	var table: Dictionary = state.journey.get("quality", {})
	var item_id: String = str(item.get("id", ""))
	if table.has(item_id):
		return float(table[item_id])
	return AlchemyMath.quality_mult(str(item.get("quality", "common")), content)


static func sell_value(content: ContentDB, item_id: String) -> float:
	var item: Dictionary = content.items.get(item_id, {})
	if item.is_empty():
		return 0.0
	return float(item.get("value", content.item_float("sell_%s" % str(item.get("kind", "")), 1.0)))


static func sell(state: GameState, content: ContentDB, item_id: String) -> SimResult:
	var have: float = ItemBag.count(state, item_id)
	var value: float = sell_value(content, item_id)
	if have <= 0.0 or value <= 0.0:
		return SimResult.fail("error.unknown_item")
	ItemBag.remove(state, item_id, have)
	JourneyPersist.part(state, "quality").erase(item_id)
	state.stones += value * have
	return SimResult.success_data({"stones": value * have})


## Bag filter groups: "all", "herb", "use" for consumables, "mat" for the rest.
static func in_group(content: ContentDB, item_id: String, group: String) -> bool:
	var kind: String = str((content.items.get(item_id, {}) as Dictionary).get("kind", ""))
	var own: String = "mat"
	if kind == "herb":
		own = "herb"
	elif ["pill", "talisman", "incense"].has(kind):
		own = "use"
	return group == "all" or group == own


## Seconds left on the buff this item grants, or charges left for a Seek Talisman.
static func remaining(state: GameState, content: ContentDB, item_id: String) -> float:
	var kind: String = str((content.items.get(item_id, {}) as Dictionary).get("use", ""))
	if kind == "seek":
		return float(state.journey.get("seek", 0))
	var buff: Dictionary = (state.journey.get("buffs", {}) as Dictionary).get(kind, {})
	return float(buff.get("left", 0.0)) if str(buff.get("id", "")) == item_id else 0.0
