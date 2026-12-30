class_name RealmLook
extends RefCounted

## Art and chips for the Secret Realm pages.

const STATS: Dictionary = {
	"atk": "ui.realm_atk",
	"hp": "ui.realm_hp",
	"cooldown": "ui.realm_cd",
	"taken": "ui.realm_taken",
	"heal": "ui.realm_heal",
}


## A seal inside a turning ring of runes.
static func crest(glyph: String, tone: String, glow: String, side: float) -> Control:
	var stage: Control = Ui.area(side)
	var mid: Vector2 = Vector2(0.5, 0.5)
	var box: Vector2 = Vector2(side, side)
	stage.add_child(Kit.pin(Kit.glow(Tokens.c(glow, 0.6)), mid, box * 1.6))
	var runes: TextureRect = Kit.picture(Kit.tex("runes"))
	runes.self_modulate = Tokens.c(glow, 0.8)
	stage.add_child(Kit.pin(runes, mid, box))
	Ui.spin(runes, 30.0)
	var seal: SealStamp = SealStamp.new(Look.glyph(glyph), tone, side * 0.42)
	stage.add_child(Kit.pin(seal, mid, box * 0.42))
	return stage


static func relic(id: String, extent: float = 128) -> RarityFrame:
	var element: String = str(Game.content.relics.get(id, {}).get("element", ""))
	var art: RarityFrame = Look.emblem("el_" + element, "spirit", extent)
	art.art_node.self_modulate = Tokens.element(element)
	return art


static func chips(deltas: Dictionary) -> HFlowContainer:
	var box: HFlowContainer = Kit.flow([], 8)
	for stat: String in deltas:
		var v: float = deltas[stat]
		var pct: String = Ui.t("ui.pct", JourneyText.pct(absf(v)))
		var text: String = "%s %s%s" % [Ui.t(STATS[stat]), "+" if v > 0.0 else "-", pct]
		box.add_child(Kit.delta(text, RealmInfo.good(stat, v)))
	return box


## Three floors to a row, snaking upward.
static func spot(i: int, total: int) -> Vector2:
	var row: int = floori(i / 3.0)
	var rows: int = ceili(total / 3.0)
	var col: int = i % 3 if row % 2 == 0 else 2 - i % 3
	var k: float = float(row) / maxf(rows - 1, 1.0)
	return Vector2(0.18 + 0.32 * col, lerpf(0.88, 0.12, k) - 0.03 * (i % 3))
