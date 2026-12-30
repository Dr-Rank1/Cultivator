class_name CodexLook
extends RefCounted

## Names, art, and facts for codex entries.


static func title(cat: String, id: String) -> String:
	match cat:
		"enemies":
			return Ui.t("enemy." + id)
		"events":
			return Ui.t("event." + id)
	return Look.item_name(id)


static func slot(cat: String, id: String, found: bool, extent: float) -> RarityFrame:
	var node: RarityFrame
	match cat:
		"enemies":
			node = Look.foe(id, extent)
		"events":
			var region: String = str(Game.content.events[id].get("region_id", ""))
			node = Look.emblem(
				"event", Look.realm(WorldInfo.unlock_realm(Game.content, region), "tier"), extent
			)
		_:
			node = Look.badge(id, 0, extent)
	if found:
		node.accessibility_name = title(cat, id)
	else:
		node.set_tier("empty")
		node.art_node.self_modulate = Tokens.c("text-muted", 0.25)
		node.accessibility_name = Ui.t("ui.unknown")
	return node


static func facts(cat: String, id: String) -> PackedStringArray:
	var db: ContentDB = Game.content
	var out: PackedStringArray = []
	match cat:
		"techniques":
			out.append(Look.realm_name(str(db.techniques[id].get("realm_id", ""))))
			out.append(JourneyText.technique(id))
			out.append(JourneyText.source(id))
		"enemies":
			var e: Dictionary = db.enemies[id]
			out.append(
				(
					"%s · %s"
					% [
						Look.realm_name(str(e.get("realm_id", ""))),
						Ui.t("element." + str(e.get("element", "")))
					]
				)
			)
			var blurb: String = "enemy.%s_blurb" % id
			if Ui.t(blurb) != blurb:
				out.append(Ui.t(blurb))
		"events":
			out.append(Look.named(db.regions, str(db.events[id].get("region_id", ""))))
			out.append(Ui.t("event.%s.1" % id))
		"artifacts":
			out.append(Ui.t("rarity." + Look.tier(id)))
			var stats: Dictionary = MetaInfo.gear_stats(db, id)
			for stat: String in stats:
				out.append(Look.stat_text(stat, stats[stat]))
			var region: String = MetaInfo.gear_region(db, id)
			if region != "":
				out.append(Ui.t("ui.found_in", Look.named(db.regions, region)))
		_:
			out.append(Ui.t("rarity." + Look.tier(id)))
			out.append(JourneyText.item_use(id))
	return out
