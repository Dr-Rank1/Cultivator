class_name CeremonyLooks
extends RefCounted

## What each kind of ceremony puts on the stage.


static func build(s: CeremonyStage) -> void:
	match s.kind:
		"major", "ascension", "rebirth", "wounded", "minor", "intro":
			_ascent(s)
		"loot", "victory", "chest", "welcome":
			_loot(s)
		"technique":
			_technique(s)
		_:
			_emblem(s)
	_rewards(s)


static func _put(
	s: CeremonyStage, node: Control, extent: Vector2, shift: Vector2 = Vector2.ZERO
) -> Control:
	s.hero.add_child(Kit.pin(node, Vector2(0.5, 0.5), extent, shift))
	return node


static func _seal(s: CeremonyStage, glyph: String, tone: String = "red") -> void:
	s.seal = SealStamp.new(Look.glyph(glyph) if glyph.length() > 1 else glyph, tone, 150)
	s.seal.visible = false
	s.seal.rotation = 0.12
	_put(s, s.seal, Vector2(150, 150), Vector2(330, -280))


static func _runes(s: CeremonyStage, extent: float, color: Color) -> void:
	var ring: TextureRect = Kit.picture(Kit.tex("runes"))
	ring.self_modulate = color
	ring.name = "Runes"
	_put(s, ring, Vector2(extent, extent))
	Ui.spin(ring, 24.0)


static func _bolts(s: CeremonyStage, color: Color) -> void:
	if Tokens.budget("shaders") <= 0 or Feel.calm():
		return
	for i: int in 2:
		var bolt: ColorRect = ColorRect.new()
		bolt.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var mat: ShaderMaterial = ShaderMaterial.new()
		mat.shader = load("res://ui/fx/ink_bolt.gdshader")
		mat.set_shader_parameter("tint", color)
		mat.set_shader_parameter("seed", float(i) * 7.0)
		bolt.material = mat
		bolt.name = "Bolt%d" % i
		Kit.fill(bolt)
		bolt.anchor_left = 0.05 + 0.5 * i
		bolt.anchor_right = 0.45 + 0.5 * i
		bolt.anchor_bottom = 0.4
		s.add_child(bolt)
		s.move_child(bolt, 1)


static func _ascent(s: CeremonyStage) -> void:
	var big: bool = s.kind != "minor"
	if big and s.kind != "intro":
		var sky: TextureRect = Ui.cover(Look.night("tribulation"))
		sky.modulate.a = 0.7
		s.add_child(sky)
		s.move_child(sky, 1)
	if s.kind in ["major", "intro", "ascension"]:
		_bolts(s, Tokens.c("azure-text") if s.kind != "ascension" else Tokens.c("gold"))
	var extent: float = 860.0 if big else 640.0
	_runes(s, extent, s.tone(0.9))
	var inner: TextureRect = Kit.picture(Kit.tex("runes"))
	inner.self_modulate = Tokens.c("jade", 0.5)
	_put(s, inner, Vector2.ONE * extent * 0.7)
	Ui.spin(inner, -16.0)
	s.figure = _put(s, Kit.picture(Kit.art("cultivator")), Vector2.ONE * extent * 0.55)
	if s.kind in CeremonyStage.MUTED:
		s.figure.self_modulate = Tokens.c("text-muted")
	var mark: String = str(s.spec.get("glyph", "rise"))
	_seal(s, mark, "azure" if s.kind in CeremonyStage.MUTED else "red")
	if s.kind == "ascension":
		_heavens(s)


static func _heavens(s: CeremonyStage) -> void:
	for i: int in 9:
		var a: float = PI + PI * float(i) / 8.0
		var star: TextureRect = Kit.glow(Tokens.c("gold"))
		_put(s, star, Vector2(120, 120), Vector2.from_angle(a) * 470.0)
		Ui.pulse(star, 0.4, 1.0, 1.2 + 0.1 * i)


static func _loot(s: CeremonyStage) -> void:
	var rank: int = Tokens.tier_rank(s.tier)
	var mist: TextureRect = Kit.picture(Kit.tex("mist"))
	mist.self_modulate = Tokens.c("text-muted", 0.5)
	mist.stretch_mode = TextureRect.STRETCH_SCALE
	_put(s, mist, Vector2(1100, 320), Vector2(0, 220))
	if CeremonyExtra.is_triumph(s):
		CeremonyExtra.triumph(s)
		_seal(s, "win")
		return
	if rank == 0 and s.kind == "loot":
		CeremonyExtra.plain(s)
		Crest.bob(s.hero, Look.tune("crest_bob"))
	if rank >= 1:
		var ring: Ring = Ring.new(s.tone(), 10.0)
		ring.track = false
		ring.ratio = 1.0
		_put(s, ring, Vector2(520, 520))
	if rank >= 2:
		_runes(s, 760, s.tone(0.8))
	if rank >= 3:
		var pillar: TextureRect = Kit.glow(s.tone(0.9))
		_put(s, pillar, Vector2(360, 1800), Vector2(0, -300))
		Ui.pulse(pillar, 0.6, 1.0)
	if rank >= 4:
		var second: TextureRect = Kit.glow(Tokens.tier_color("heaven", 0.6))
		_put(s, second, Vector2(700, 1400), Vector2(0, -200))
		Ui.pulse(second, 1.0, 0.3)
	var items: Dictionary = s.spec.get("items", {})
	if s.kind in ["chest", "welcome"] or items.is_empty():
		s.figure = _put(s, Kit.picture(Kit.art("chest")), Vector2(440, 420))
	else:
		var best: String = items.keys()[0]
		for id: String in items:
			if Tokens.tier_rank(Look.tier(id)) > Tokens.tier_rank(Look.tier(best)):
				best = id
		var art: RarityFrame = Look.badge(best, float(items[best]), 360)
		art.set_tier(s.tier)
		s.figure = _put(s, art, Vector2(360, 360))
		if s.sub.text == "":
			s.sub.text = "%s · %s" % [Look.item_name(best), Ui.t("rarity." + s.tier)]
			s.sub.visible = true
	if s.kind == "victory":
		_seal(s, "win")


static func _technique(s: CeremonyStage) -> void:
	var id: String = str(s.spec.get("id", ""))
	_runes(s, 820, s.tone(0.6))
	var body: VBoxContainer = (
		Kit
		. col(
			[
				Ui.center(Look.badge(id, 0, 200)),
				Kit.label(Look.item_name(id), "LabelInkHeading", true),
				Kit.label(JourneyText.technique(id), "LabelInk", true),
			],
			24
		)
	)
	body.alignment = BoxContainer.ALIGNMENT_CENTER
	var scroll: PanelContainer = Kit.panel("PanelScroll", body)
	s.figure = _put(s, scroll, Vector2(900, 560))
	scroll.grow_vertical = Control.GROW_DIRECTION_BOTH
	_seal(s, "tech")


static func _emblem(s: CeremonyStage) -> void:
	_runes(s, 620, s.tone(0.7))
	var glyph: String = str(s.spec.get("icon", "achievement"))
	if s.kind == "defeat":
		s.figure = _put(s, SealStamp.new(Look.glyph("lose"), "red", 280), Vector2(280, 280))
		return
	var disc: TextureRect = Kit.picture(Kit.tex("round_on"))
	disc.add_child(Kit.fill(Kit.glyph(glyph, 0, Tokens.c("gold")), 70))
	s.figure = _put(s, disc, Vector2(300, 300))


static func _rewards(s: CeremonyStage) -> void:
	var stats: Array = s.spec.get("stats", [])
	if not stats.is_empty():
		var box: VBoxContainer = Kit.col([], 12)
		for row: Array in stats:
			var line: HBoxContainer = Ui.stat(row[0], row[1], "")
			s.counters.append([Ui.text_of(line), float(row[2]), float(row[3]), str(row[4])])
			Ui.text_of(line).text = str(row[4]) % Kit.num(float(row[2]))
			box.add_child(line)
		s.rewards.add_child(Kit.panel("PanelLacquer", box))
	var items: Dictionary = s.spec.get("items", {})
	if not items.is_empty() and not (s.kind == "loot" and items.size() == 1):
		var grid: HFlowContainer = Look.rewards(items, 144 if items.size() <= 10 else 112)
		grid.name = "Items"
		s.rewards.add_child(grid)
	var opened: Array = s.spec.get("unlocks", [])
	if not opened.is_empty():
		var chips: HFlowContainer = Kit.flow([Kit.chip(Ui.t("ui.unlocked"), "lock", "Gold")], 8)
		for key: String in opened:
			chips.add_child(Kit.chip(Ui.t(key), "check", "Jade"))
		s.rewards.add_child(chips)


static func anticipate(s: CeremonyStage, time: float) -> void:
	if Feel.calm() or s.figure == null:
		return
	if s.kind in ["chest", "welcome"]:
		var tw: Tween = Ui.tween(s.figure)
		for i: int in 6:
			tw.tween_property(
				s.figure, "offset_transform_rotation", 0.08 * (1 - 2 * (i % 2)), time / 7.0
			)
		tw.tween_property(s.figure, "offset_transform_rotation", 0.0, time / 7.0)


static func settle_in(s: CeremonyStage) -> void:
	if s.figure is TextureRect and (s.figure as TextureRect).texture == Kit.art("chest"):
		(s.figure as TextureRect).texture = Kit.art("chest_open")
	if s.figure != null:
		s.figure.offset_transform_rotation = 0.0


static func reveal(s: CeremonyStage, time: float) -> void:
	if Feel.calm() or s.figure == null:
		return
	if s.kind == "technique":
		var tw: Tween = s.figure.get_meta("feel")
		tw.kill()
		s.figure.offset_transform_scale = Vector2(1.0, 0.05)
		var roll: Tween = Ui.tween(s.figure).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		roll.tween_property(s.figure, "offset_transform_scale", Vector2.ONE, time)
		s.figure.set_meta("feel", roll)
	elif s.kind in ["loot", "victory"]:
		s.figure.offset_transform_position = Vector2(0, 200)
		Ui.tween(s.figure).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT).tween_property(
			s.figure, "offset_transform_position", Vector2.ZERO, time
		)
	var rank: int = Tokens.tier_rank(s.tier)
	if s.kind in ["loot", "chest", "victory"] and rank >= 2:
		Feel.burst(s.center(), s.tone(), int(Tokens.tier_value("rarity_burst", s.tier)))
		if rank >= 4:
			Feel.burst(s.center() + Vector2(0, -400), Tokens.tier_color("heaven"), 40)
	if CeremonyExtra.is_triumph(s):
		Feel.burst(s.center(), s.tone(), int(Tokens.tier_value("rarity_burst", "earth")))
	if s.kind in ["major", "ascension"]:
		shockwave(s, s.center())


static func reward(s: CeremonyStage) -> void:
	var grid: Node = s.rewards.get_node_or_null("Items")
	if grid == null or Feel.calm():
		return
	var i: int = 0
	for node: Control in grid.get_children():
		Feel.pop_in(node, 0.12 * mini(i, 10))
		i += 1


## Screen-reading ripple. High quality only.
static func shockwave(host: Control, at: Vector2) -> void:
	if Tokens.budget("screen") <= 0 or Feel.calm():
		return
	var rect: ColorRect = Ui.veil(Color.WHITE)
	var mat: ShaderMaterial = ShaderMaterial.new()
	mat.shader = load("res://ui/fx/shockwave.gdshader")
	var view: Vector2 = host.get_viewport_rect().size
	mat.set_shader_parameter("origin", at / view)
	mat.set_shader_parameter("aspect", view.y / view.x)
	rect.material = mat
	host.add_child(rect)
	var tw: Tween = Ui.tween(rect)
	tw.tween_method(func(v: float) -> void: mat.set_shader_parameter("wave", v), 0.0, 1.0, 0.7)
	tw.tween_callback(rect.queue_free)
