class_name JourneyText
extends RefCounted

## Player-facing descriptions of loot, techniques, items, and map nodes.

const PERCENT_USES: Array[String] = ["qi", "heal", "atk", "shield", "swift", "qi_gain", "hp"]


static func t(key: String) -> String:
	return TranslationServer.translate(key)


static func pct(value: float) -> String:
	return NumberFormat.format(roundf(value * 100.0))


static func item_name(item_id: String) -> String:
	if Game.content.artifacts.has(item_id):
		return t("artifact.%s" % item_id)
	return t("item.%s" % item_id)


static func bonus_lines(rows: Array) -> PackedStringArray:
	var lines: PackedStringArray = PackedStringArray()
	var counts: Dictionary = {}
	for row: Dictionary in rows:
		var id: String = str(row.get("id", ""))
		match str(row.get("kind", "")):
			"technique":
				lines.append(t("ui.loot_learned") % t("technique.%s" % id))
			"artifact":
				lines.append(t("ui.loot_artifact") % t("artifact.%s" % id))
			_:
				counts[id] = int(counts.get(id, 0)) + 1
	for id: String in counts.keys():
		lines.append("%s %s" % [item_name(id), NumberFormat.format(float(counts[id]))])
	return lines


static func loot(data: Dictionary) -> PackedStringArray:
	var lines: PackedStringArray = PackedStringArray()
	var item_id: String = str(data.get("item", ""))
	if item_id != "" and float(data.get("amount", 0.0)) > 0.0:
		lines.append("%s %s" % [item_name(item_id), NumberFormat.format(float(data["amount"]))])
	if float(data.get("stones", 0.0)) > 0.0:
		lines.append("%s %s" % [item_name("stones"), NumberFormat.format(float(data["stones"]))])
	lines.append_array(bonus_lines(data.get("bonus", [])))
	return lines


static func node(node_id: String) -> String:
	var info: Dictionary = WorldDrops.preview(Game.sim.state, Game.content, node_id)
	var lines: PackedStringArray = PackedStringArray()
	var enemy_id: String = str(info["enemy"])
	if enemy_id != "":
		var enemy: Dictionary = Game.content.enemies.get(enemy_id, {})
		var element: String = str(enemy.get("element", ""))
		var foe: String = (
			"%s (%s %s)"
			% [t("enemy.%s" % enemy_id), InkTheme.element_glyph(element), t("element.%s" % element)]
		)
		lines.append(t("ui.node_foe") % foe)
	var names: PackedStringArray = PackedStringArray()
	for item_id: String in info["items"]:
		names.append(item_name(item_id))
	if not names.is_empty():
		lines.append(t("ui.node_finds") % ", ".join(names))
	if str(info["teach"]) != "":
		lines.append(t("ui.node_teach") % t("technique.%s" % str(info["teach"])))
	return "\n".join(lines)


static func technique_title(tech_id: String) -> String:
	var tech: Dictionary = Game.content.techniques.get(tech_id, {})
	var element: String = str(tech.get("element", ""))
	return "%s %s" % [InkTheme.element_glyph(element), t("technique.%s" % tech_id)]


static func technique(tech_id: String) -> String:
	var tech: Dictionary = Game.content.techniques.get(tech_id, {})
	var parts: PackedStringArray = PackedStringArray()
	parts.append(t("element.%s" % str(tech.get("element", ""))))
	(
		parts
		. append(
			(
				t("ui.tech_stats")
				% [
					NumberFormat.format(float(tech.get("power", 0.0))),
					NumberFormat.format(float(tech.get("qi_cost", 0.0))),
					LocaleText.count("unit.second", float(tech.get("cooldown_ticks", 0)) / 10.0),
				]
			)
		)
	)
	for effect: Dictionary in tech.get("effects", []):
		var kind: String = str(effect.get("kind", ""))
		var line: String = t("fx.%s" % kind)
		if kind == "status":
			line = line % t("status.%s" % str(effect.get("status", "")))
		elif kind == "resource":
			line = line % NumberFormat.format(float(effect.get("amount", 0.0)))
		elif kind != "dispel":
			line = line % pct(float(effect.get("frac", 0.0)))
		parts.append(line)
	return " · ".join(parts)


static func source(tech_id: String) -> String:
	var found: Dictionary = Loadout.source(Game.content, tech_id)
	var kind: String = str(found.get("kind", "start"))
	var id: String = str(found.get("id", ""))
	var line: String = t("src.%s" % kind)
	if kind == "start":
		return line
	var key: String = Game.content.realm_name_key(id) if kind == "realm" else "%s.%s" % [kind, id]
	return line % t(key)


static func item_use(item_id: String) -> String:
	var state: GameState = Game.sim.state
	var item: Dictionary = Game.content.items.get(item_id, {})
	var use: String = str(item.get("use", "none"))
	var value: float = float(item.get("power", 0.0))
	var key: String = "use.%s" % use
	if str(item.get("kind", "")) == "pill":
		value = float(AlchemyFlow.preview_use(state, Game.content, item_id)["predicted"])
	elif use == "atk":
		key = "use.buff_atk"
	var shown: String = pct(value) if PERCENT_USES.has(use) else NumberFormat.format(value)
	var line: String = t(key)
	if item.has("seconds"):
		return line % [shown, LocaleText.count("unit.second", float(item["seconds"]))]
	return line % shown if line.contains("%s") else line


static func item_status(item_id: String) -> String:
	var state: GameState = Game.sim.state
	var item: Dictionary = Game.content.items.get(item_id, {})
	var lines: PackedStringArray = PackedStringArray([item_use(item_id)])
	if (state.journey.get("quality", {}) as Dictionary).has(item_id):
		if str(item.get("kind", "")) == "pill":
			lines.append(t("ui.potency") % pct(Consumables.quality_mult(state, Game.content, item)))
	var left: float = Consumables.remaining(state, Game.content, item_id)
	if left > 0.0 and str(item.get("use", "")) == "seek":
		lines.append(t("ui.seek_left") % NumberFormat.format(left))
	elif left > 0.0:
		lines.append(t("ui.buff_left") % LocaleText.countdown(left))
	return "\n".join(lines)


static func actor_status(actor: CombatActor) -> String:
	var parts: PackedStringArray = PackedStringArray()
	if actor.shield >= 1.0:
		parts.append(t("ui.shield") % NumberFormat.format(roundf(actor.shield)))
	for row: Dictionary in actor.statuses:
		if int(row.get("ticks", 0)) > 0:
			parts.append(t("status.%s" % str(row.get("id", ""))))
	return "" if parts.is_empty() else "  " + " ".join(parts)
