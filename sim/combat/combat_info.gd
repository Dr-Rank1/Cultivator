class_name CombatInfo
extends RefCounted

## Read-only answers for the duel screen.


static func is_boss(content: ContentDB, enemy_id: String) -> bool:
	return bool((content.enemies.get(enemy_id, {}) as Dictionary).get("boss", false))


## What kind of move is coming: an effect kind, "area", or "single".
static func intent_kind(intent: Dictionary) -> String:
	var effects: Array = intent.get("effects", [])
	if str(intent.get("targeting", "single")) == "area":
		return "area"
	for effect: Dictionary in effects:
		var kind: String = str(effect.get("kind", ""))
		if kind != "damage":
			return kind
	return "single"


static func harms(kind: String) -> bool:
	return kind in ["single", "area", "status", "damage"]


## 1 when the move is announced, 0 at impact.
static func telegraph(sim: CombatSim) -> float:
	var total: float = float(sim.current_intent().get("telegraph_ticks", 12))
	return clampf(float(sim.state.telegraph_left) / maxf(total, 1.0), 0.0, 1.0)


## True while a parry now would meet the coming move.
static func parry_open(sim: CombatSim) -> bool:
	var left: int = sim.state.telegraph_left
	return left > 0 and left - 1 <= sim.tune().parry_window and not sim.state.enemy.staggered


static func cost(content: ContentDB, id: String) -> float:
	return float((content.techniques.get(id, {}) as Dictionary).get("qi_cost", 0.0))


static func element(content: ContentDB, id: String) -> String:
	return str((content.techniques.get(id, {}) as Dictionary).get("element", "wood"))


static func cooldown(sim: CombatSim, id: String) -> float:
	var tech: Dictionary = sim.content().techniques.get(id, {})
	var total: float = float(tech.get("cooldown_ticks", 1)) * sim.state.player.cooldown_mult
	return clampf(float(sim.state.player.cooldowns.get(id, 0)) / maxf(total, 1.0), 0.0, 1.0)


static func cast_block(sim: CombatSim, id: String) -> String:
	if int(sim.state.player.cooldowns.get(id, 0)) > 0:
		return "ui.tech_cooling"
	if sim.state.player.qi < cost(sim.content(), id):
		return "ui.tech_no_qi"
	return ""


static func overcomes(attacker: String, defender: String) -> bool:
	return str(CombatMath.OVERCOMES.get(attacker, "")) == defender


static func next_link(actor: CombatActor) -> String:
	return str(CombatMath.GENERATES.get(actor.last_element, ""))


## Four elements in generating order, ending the lit run on the last one cast.
static func chain(actor: CombatActor, content: ContentDB) -> Array[String]:
	var out: Array[String] = []
	var order: Array[String] = CombatMath.ELEMENTS
	var lit: int = actor.resonance
	var last: int = maxi(order.find(actor.last_element), 0)
	var start: int = last - lit + 1 if actor.last_element != "" else 0
	for i: int in content.combat_int("resonance_max_stacks", 4):
		out.append(order[posmod(start + i, order.size())])
	return out


static func ratio(value: float, total: float) -> float:
	return clampf(value / maxf(total, 1.0), 0.0, 1.0)


static func statuses(actor: CombatActor) -> Array[String]:
	var out: Array[String] = []
	for row: Dictionary in actor.statuses:
		if int(row.get("ticks", 0)) > 0:
			out.append(str(row.get("id", "")))
	return out


## How the move that just landed was met.
static func met(sim: CombatSim, intent: Dictionary) -> String:
	var p: CombatActor = sim.state.player
	if p.parry_tick >= 0 and sim.state.tick - p.parry_tick <= sim.tune().parry_window:
		return "parry"
	if str(intent.get("targeting", "single")) == "single" and p.dodge_left > 0:
		return "dodge"
	return "guard" if p.guarding else "hit"
