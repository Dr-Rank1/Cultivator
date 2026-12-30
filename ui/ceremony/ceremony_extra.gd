class_name CeremonyExtra
extends RefCounted

## Dressing for the plainest reveals: a Mortal find and a victory without loot.

const MID: Vector2 = Vector2(0.5, 0.5)


static func _put(s: CeremonyStage, node: Control, extent: Vector2, shift: Vector2) -> void:
	s.hero.add_child(Kit.pin(node, MID, extent, shift))


## An ink brush circle and a few drifting motes. Mortal keeps its lack of glow.
static func plain(s: CeremonyStage) -> void:
	var ink: Control = Ui.area()
	ink.name = "InkCircle"
	ink.draw.connect(_circle.bind(ink, s.tone()))
	_put(s, ink, Vector2(620, 620), Vector2.ZERO)
	Ui.spin(ink, 60.0)
	var low: TextureRect = Kit.picture(Kit.tex("mist"))
	low.self_modulate = Tokens.c("text-muted", 0.35)
	low.stretch_mode = TextureRect.STRETCH_SCALE
	_put(s, low, Vector2(900, 240), Vector2(0, -250))
	if not Feel.calm():
		low.offset_transform_enabled = true
		Feel.loop(low, "offset_transform_position:x", -80.0, 80.0, 8.0)
	for i: int in int(Look.tune("plain_motes")):
		var a: float = TAU * float(i) / Look.tune("plain_motes") + 0.4
		var mote: TextureRect = Kit.picture(Kit.tex("mote"))
		mote.self_modulate = Tokens.c("text-light", 0.7)
		_put(s, mote, Vector2(28, 28), Vector2.from_angle(a) * (300.0 + 50.0 * (i % 3)))
		Crest.bob(mote, 18.0, 2.4 + 0.4 * (i % 4))
		Ui.pulse(mote, 0.2, 1.0, 1.6 + 0.3 * (i % 3))


static func _circle(node: Control, tone: Color) -> void:
	var mid: Vector2 = node.size * 0.5
	var r: float = node.size.x * 0.44
	var steps: int = 48
	for i: int in steps:
		var k: float = float(i) / steps
		var a: float = TAU * 0.92 * k
		var w: float = lerpf(26.0, 4.0, k)
		node.draw_arc(
			mid, r, a, a + TAU * 0.92 / steps + 0.01, 3, Color(tone, 0.75 - 0.4 * k), w, true
		)
	for i: int in 5:
		var at: Vector2 = mid + Vector2.from_angle(-0.1 - 0.09 * i) * (r + 14.0 * (i % 2))
		node.draw_circle(at, 7.0 - i, Color(tone, 0.6))


## Crossed swords in a laurel, over the fading shape of the beaten foe.
static func triumph(s: CeremonyStage) -> void:
	var foe: String = str(s.spec.get("foe", ""))
	if Game.content.enemies.has(foe):
		var sky: TextureRect = Ui.cover(
			Look.night(Look.realm(str(Game.content.enemies[foe].get("realm_id", "")), "bg"))
		)
		sky.modulate.a = 0.45
		s.add_child(sky)
		s.move_child(sky, 1)
		var shade: TextureRect = Kit.picture(Kit.icon(Look.beast(foe)))
		shade.self_modulate = Tokens.c("ink-night", 0.85)
		_put(s, shade, Vector2(760, 760), Vector2(0, -40))
	var runes: TextureRect = Kit.picture(Kit.tex("runes"))
	runes.self_modulate = s.tone(0.8)
	runes.name = "Runes"
	_put(s, runes, Vector2(800, 800), Vector2.ZERO)
	Ui.spin(runes, 24.0)
	s.figure = Kit.picture(Kit.art("victory"))
	_put(s, s.figure, Vector2(620, 620), Vector2.ZERO)
	Crest.bob(s.hero, Look.tune("crest_bob"))


static func is_triumph(s: CeremonyStage) -> bool:
	return s.kind == "victory" and (s.spec.get("items", {}) as Dictionary).is_empty()
