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
	stage.name = "Crest"
	stage.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var mid: Vector2 = Vector2(0.5, 0.5)
	var halo: Control = Kit.glow(Tokens.c(glow, 0.6))
	var runes: TextureRect = Kit.picture(Kit.tex("runes"))
	runes.self_modulate = Tokens.c(glow, 0.8)
	var seal: SealStamp = SealStamp.new(Look.glyph(glyph), tone, side * 0.42)
	var fit: Callable = func() -> void:
		var now: float = clampf(stage.size.y, side, Look.tune("crest_grow"))
		var box: Vector2 = Vector2(now, now)
		Kit.pin(halo, mid, box * 1.6)
		Kit.pin(runes, mid, box)
		Kit.pin(seal, mid, box * 0.42)
		(seal.get_child(1) as Label).add_theme_font_size_override("font_size", int(now * 0.26))
	fit.call()
	for node: Control in [halo, runes, seal]:
		stage.add_child(node)
	stage.resized.connect(fit)
	Ui.spin(runes, 30.0)
	return stage


## Facts about the chosen tier.
static func tier_facts() -> HFlowContainer:
	var span: Vector2i = CrestInfo.realm_floors(Game.content)
	var box: HFlowContainer = Kit.flow(
		[Kit.chip(Ui.t("ui.realm_span", [Kit.num(span.x), Kit.num(span.y)]), "realm", "Azure")], 8
	)
	var best: int = Game.sim.state.realm_tier_cleared
	if best > 0:
		box.add_child(Kit.chip(Ui.t("ui.realm_best", Kit.num(best)), "check", "Jade"))
	return box


## What a finished run achieved.
static func recap(box: VBoxContainer) -> void:
	var s: GameState = Game.sim.state
	var run: Dictionary = s.realm_run
	(
		box
		. add_child(
			(
				Kit
				. flow(
					[
						Kit.chip(
							"%s %s" % [Ui.t("ui.secret_tier"), Kit.num(run.get("tier", 1))], "realm"
						),
						Kit.chip(
							(
								"%s %s"
								% [
									Ui.t("ui.realm_floors"),
									Crest.of(CrestInfo.floors_done(s), run.get("floors", 0))
								]
							),
							"up",
							"Gold"
						),
					],
					8
				)
			)
		)
	)


static func held(box: VBoxContainer) -> void:
	var owned: Array[String] = RelicStack.owned(Game.sim.state)
	if owned.is_empty():
		return
	var row: HFlowContainer = Kit.flow([], 8)
	for id: String in owned:
		row.add_child(relic(id, 96))
	box.add_child(Ui.note(Ui.t("ui.realm_held"), true))
	box.add_child(row)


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
