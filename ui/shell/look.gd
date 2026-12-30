# gdlint: disable=max-public-methods
class_name Look
extends RefCounted

## Maps content to icons, tiers, and names. Data lives in data/ui_look.json.

static var _data: Dictionary = {}
static var _mats: Dictionary = {}


static func data() -> Dictionary:
	if _data.is_empty():
		_data = JSON.parse_string(FileAccess.get_file_as_string("res://data/ui_look.json"))
	return _data


static func of(table: String, key: String, fallback: Variant = "sparkle") -> Variant:
	return (data().get(table, {}) as Dictionary).get(key, fallback)


static func tune(key: String) -> float:
	return float(of("tune", key, 0.0))


static func glyph(key: String) -> String:
	return str(of("glyphs", key, ""))


static func night(file: String) -> Texture2D:
	return Kit._load("res://assets/ui/night/%s.webp" % file)


static func realm(realm_id: String, key: String) -> String:
	return str((of("realms", realm_id, {}) as Dictionary).get(key, ""))


static func realm_name(realm_id: String) -> String:
	return Ui.t(Game.content.realm_name_key(realm_id))


static func stage(realm_id: String, index: int) -> String:
	if index >= Game.content.stage_count(realm_id):
		return Ui.t("ui.stage_peak")
	return Ui.t("ui.stage_n", Kit.num(index + 1))


static func named(table: Dictionary, id: String) -> String:
	return Ui.t(str((table.get(id, {}) as Dictionary).get("name_key", "")))


static func item_name(id: String) -> String:
	if Game.content.techniques.has(id):
		return Ui.t("technique." + id)
	return JourneyText.item_name(id)


static func tier(id: String) -> String:
	var db: ContentDB = Game.content
	if db.artifacts.has(id):
		return str(db.artifacts[id].get("rarity", "mortal"))
	if db.techniques.has(id):
		return realm(str(db.techniques[id].get("realm_id", "")), "tier")
	var money: Array = of("currency", id, [])
	if not money.is_empty():
		return money[2]
	if LifeInfo.is_secret_mat(db, id):
		return "heaven"
	var item: Dictionary = db.items.get(id, {})
	if str(item.get("use", "")) == "gate":
		return "earth"
	return str(of("kind_tiers", str(item.get("kind", "")), "mortal"))


static func best_tier(items: Dictionary) -> String:
	var best: String = "mortal"
	for id: String in items:
		if Tokens.tier_rank(tier(id)) > Tokens.tier_rank(best):
			best = tier(id)
	return best


static func icon(id: String) -> String:
	var db: ContentDB = Game.content
	if db.artifacts.has(id):
		return str(db.artifacts[id].get("slot", "weapon"))
	if db.techniques.has(id):
		return tech_icon(id)
	var money: Array = of("currency", id, [])
	if not money.is_empty():
		return money[0]
	if _mats.is_empty():
		var drops: Dictionary = db.drops.get("enemies", {})
		for enemy_id: String in drops:
			_mats[str(drops[enemy_id].get("mat", ""))] = beast(enemy_id)
	var special: String = str(of("items", id, ""))
	if special != "":
		return special
	if _mats.has(id):
		return _mats[id]
	var kind: String = str((db.items.get(id, {}) as Dictionary).get("kind", "mat"))
	return str(of("kinds", kind, kind))


static func tech_icon(id: String) -> String:
	var tech: Dictionary = Game.content.techniques.get(id, {})
	var effects: Array = tech.get("effects", [])
	if not effects.is_empty():
		var kind: String = str(effects[0].get("kind", ""))
		if kind == "status":
			return str(of("status", str(effects[0].get("status", "")), "debuff"))
		return str(of("intents", kind, "attack"))
	if str(tech.get("targeting", "")) == "area":
		return "area"
	return "el_" + str(tech.get("element", "wood"))


static func tint(id: String) -> Color:
	var db: ContentDB = Game.content
	if db.techniques.has(id):
		return Tokens.element(str(db.techniques[id].get("element", "")))
	if db.artifacts.has(id):
		return Tokens.element(str(db.artifacts[id].get("element", "")))
	var money: Array = of("currency", id, [])
	if not money.is_empty():
		return Tokens.c(money[1])
	var kind: String = str((db.items.get(id, {}) as Dictionary).get("kind", ""))
	return Tokens.c(str(of("kind_tones", kind, "text-light")))


static func beast(enemy_id: String) -> String:
	return str(of("beasts", enemy_id, "b_ghost"))


static func slot(id: String, amount: float = 0.0, extent: float = 0.0) -> RarityFrame:
	var node: RarityFrame = RarityFrame.new(tier(id), Kit.icon(icon(id)), extent)
	node.art_node.self_modulate = tint(id)
	node.accessibility_name = item_name(id)
	node.set_count(amount)
	return node


## Non-interactive slot for rows and displays.
static func badge(id: String, amount: float = 0.0, extent: float = 112.0) -> RarityFrame:
	var node: RarityFrame = slot(id, amount, extent)
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return node


static func rewards(items: Dictionary, extent: float = 128.0) -> HFlowContainer:
	var box: HFlowContainer = Kit.flow([], 16)
	for id: String in items:
		var node: RarityFrame = badge(id, float(items[id]), extent)
		node.count_node.text = Kit.num(float(items[id]))
		box.add_child(node)
	return box


static func reward_chips(items: Dictionary) -> HFlowContainer:
	var box: HFlowContainer = Kit.flow([], 8)
	box.alignment = FlowContainer.ALIGNMENT_BEGIN
	for id: String in items:
		box.add_child(Kit.chip(Kit.num(float(items[id])), icon(id), "Gold"))
	return box


static func time(seconds: float) -> String:
	var s: int = int(ceil(maxf(seconds, 0.0)))
	if s < 60:
		return Ui.t("ui.t_s", str(s))
	if s < 3600:
		return Ui.t("ui.t_ms", [str(s / 60), str(s % 60)])
	return Ui.t("ui.t_hm", [str(s / 3600), str((s % 3600) / 60)])


static func years(value: float) -> String:
	if value < 1.0:
		return Ui.t("ui.days_n", Kit.num(maxf(roundf(value * 365.0), 1.0)))
	return Ui.t("ui.puppet_years", Kit.num(snappedf(value, 0.1)))


static func npc_name(row: Dictionary) -> String:
	var key: String = str(row.get("key", ""))
	return Ui.t(key) if key != "" else str(row.get("name", ""))


static func npc_seal(row: Dictionary, extent: float) -> SealStamp:
	if bool(row.get("player", false)):
		return my_seal(extent)
	var seals: Array = data()["seals"]
	var h: int = absi(str(row.get("name", "")).hash())
	var tones: Array[String] = ["red", "jade", "azure", "gold"]
	if bool(row.get("rival", false)):
		return SealStamp.new("seal_dragon", "red", extent)
	return SealStamp.new(seals[h % seals.size()], tones[(h / 7) % tones.size()], extent)


static func my_seal(extent: float) -> SealStamp:
	var worn: Dictionary = Honors.worn(Game.sim.state, Game.content)
	return SealStamp.new(str(worn.get("seal", "seal_peak")), str(worn.get("tone", "red")), extent)


static func stat_text(stat: String, value: float) -> String:
	return stat_shape(stat, value) % Kit.num(stat_number(stat, value))


static func stat_number(stat: String, value: float) -> float:
	return snappedf(absf(value) * (100.0 if stat in ["qi_gain", "cooldown"] else 1.0), 0.1)


## stat_text with an open %s where the number goes.
static func stat_shape(stat: String, value: float) -> String:
	var shown: String = Ui.t("ui.pct", "%s") if stat in ["qi_gain", "cooldown"] else "%s"
	shown = shown.replace("%", "%%").replace("%%s", "%s")
	return "%s %s%s" % [Ui.t("stat." + stat), "-" if value < 0.0 else "+", shown]


static func gear(inst: Dictionary, extent: float = 0.0) -> RarityFrame:
	var node: RarityFrame = slot(str(inst.get("def_id", "")), 0, extent)
	node.set_tier(str(inst.get("rarity", "mortal")))
	return node


static func empty_slot(glyph_name: String, extent: float = 0.0) -> RarityFrame:
	var node: RarityFrame = RarityFrame.new("empty", Kit.icon(glyph_name), extent)
	node.art_node.self_modulate = Tokens.c("text-muted", 0.4)
	return node


## Art beside a few lines, for the top of a sheet.
static func hero(art_node: Control, lines: Array) -> HBoxContainer:
	var box: VBoxContainer = Kit.col(lines, 12)
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	return Kit.row([art_node, box], 32)


static func toxicity(now: float, next: float = -1.0, owner: Object = null) -> VBoxContainer:
	var shape: String = "%s"
	if next >= 0.0:
		shape = Crest.pattern("ui.from_to", Kit.num(roundf(next)))
	var row: HBoxContainer = Ui.stat(
		"debuff", Ui.t("ui.toxicity"), shape % Kit.num(roundf(now)), "cinnabar-text"
	)
	if owner == null:
		return Kit.col([row, Ui.bar("BarHP", now / 100.0)], 8)
	Crest.count(owner, "tox", Ui.text_of(row), roundf(now), shape)
	return Kit.col([row, Crest.bar(owner, "tox_bar", "BarHP", now / 100.0)], 8)


## Non-interactive framed glyph.
static func emblem(
	glyph_name: String, tier_name: String = "mortal", extent: float = 112
) -> RarityFrame:
	var node: RarityFrame = RarityFrame.new(tier_name, Kit.icon(glyph_name), extent)
	node.art_node.self_modulate = Tokens.c("gold")
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return node


static func foe(enemy_id: String, extent: float = 112) -> RarityFrame:
	var row: Dictionary = Game.content.enemies.get(enemy_id, {})
	var node: RarityFrame = emblem(
		beast(enemy_id), realm(str(row.get("realm_id", "")), "tier"), extent
	)
	node.art_node.self_modulate = Tokens.element(str(row.get("element", "")))
	node.accessibility_name = Ui.t("enemy." + enemy_id)
	return node
