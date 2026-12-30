class_name Crest
extends RefCounted

## Header pieces that give a list or sheet one focal point, and numbers that survive rebuilds.

const MID: Vector2 = Vector2(0.5, 0.5)


## A framed painting with content over it. `dim` darkens the painting behind text.
static func banner(scene: String, content: Control, dim: float = 0.78) -> PanelContainer:
	var frame: PanelContainer = Kit.panel("RowCardOn")
	frame.name = "Crest"
	var back: Control = Ui.area()
	back.clip_contents = true
	back.add_child(Ui.cover(Look.night(scene)))
	back.add_child(Ui.veil(Tokens.c("ink-night", dim)))
	back.add_child(Ui.fade(Tokens.c("ink-night", 0.8), 0.4, 1.0))
	frame.add_child(back)
	frame.add_child(Kit.pad(content, 20, 20, 20))
	return frame


## Art on the left, lines on the right.
static func side(scene: String, art: Control, lines: Array, dim: float = 0.78) -> PanelContainer:
	var box: VBoxContainer = Kit.col(lines, 8)
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	return banner(scene, Kit.row([art, box], 24), dim)


## Art above centered lines.
static func stack(scene: String, art: Control, lines: Array, dim: float = 0.6) -> PanelContainer:
	var box: VBoxContainer = Kit.col([art] + lines, 8)
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	return banner(scene, box, dim)


## A square stage holding `art` inside a glow and turning runes, or a progress ring.
static func stage(
	art: Control, side_px: float, tone: Color, inner: float = 0.56, ratio: float = -1.0
) -> Control:
	var box: Vector2 = Vector2(side_px, side_px)
	var node: Control = Ui.area(side_px)
	node.custom_minimum_size.x = side_px
	node.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	node.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	node.add_child(Kit.pin(Kit.glow(Color(tone, 0.5)), MID, box * 1.5))
	if ratio < 0.0:
		var runes: TextureRect = Kit.picture(Kit.tex("runes"))
		runes.self_modulate = Color(tone, 0.7)
		node.add_child(Kit.pin(runes, MID, box))
		if Tokens.budget("layers") > 0:
			Ui.spin(runes, Look.tune("crest_spin"))
	else:
		var ring: Ring = Ring.new(tone, maxf(side_px * 0.06, 8.0))
		node.add_child(Kit.pin(ring, MID, box))
		ring.show_ratio(ratio)
		if not Feel.calm() and ratio > 0.0:
			ring.show_ratio(0.0)
			Ui.tween(ring).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT).tween_method(
				ring.show_ratio, 0.0, ratio, Tokens.t("count")
			)
	if not art is BaseButton:
		art.custom_minimum_size = Vector2.ZERO
	node.add_child(Kit.pin(art, MID, box * inner))
	return node


## Lets a stage fill spare height, growing its contents up to `most` pixels.
static func grow(node: Control, most: float) -> Control:
	var side: float = node.custom_minimum_size.y
	node.name = "Crest"
	node.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var sizes: Array[Vector2] = []
	for child: Control in node.get_children():
		sizes.append(Vector2(child.offset_right - child.offset_left, 0.0))
	node.resized.connect(
		func() -> void:
			var k: float = clampf(node.size.y, side, most) / side
			for i: int in sizes.size():
				var now: float = sizes[i].x * k
				Kit.pin(node.get_child(i), MID, Vector2(now, now))
				var seal: SealStamp = node.get_child(i) as SealStamp
				if seal != null:
					Kit.fill(seal.get_child(0), now * 0.2)
	)
	return node


static func glyph(
	mark: String, side_px: float, tone: String = "gold", ratio: float = -1.0
) -> Control:
	var art: TextureRect = Kit.picture(Kit.icon(mark))
	art.self_modulate = Tokens.c(tone)
	return stage(art, side_px, Tokens.c(tone), 0.5, ratio)


static func art(file: String, side_px: float, tone: Color) -> Control:
	var pic: TextureRect = Kit.picture(Kit.art(file))
	var node: Control = stage(pic, side_px, tone, 0.86)
	bob(pic, Look.tune("crest_bob"))
	return node


## The foe as it appears in a duel: an ink silhouette with a rim in its element.
static func foe(enemy_id: String, side_px: float) -> Control:
	var row: Dictionary = Game.content.enemies.get(enemy_id, {})
	var tone: Color = Tokens.element(str(row.get("element", "")))
	var rim: TextureRect = Kit.picture(Kit.icon(Look.beast(enemy_id)))
	rim.self_modulate = tone
	var body: TextureRect = Kit.picture(rim.texture)
	body.self_modulate = Tokens.c("ink-night")
	rim.add_child(Kit.fill(body, side_px * 0.025))
	var boss: bool = CombatInfo.is_boss(Game.content, enemy_id)
	var node: Control = stage(rim, side_px, Tokens.c("cinnabar") if boss else tone, 0.74)
	bob(rim, Look.tune("crest_bob"))
	return node


static func bob(node: Control, by: float, time: float = 0.0) -> void:
	if Feel.calm() or Tokens.budget("layers") <= 0:
		return
	node.offset_transform_enabled = true
	Feel.loop(
		node, "offset_transform_position:y", -by, by, time if time > 0.0 else Tokens.t("breath")
	)


## Chips aligned to the left edge.
static func chips(items: Array) -> HFlowContainer:
	var box: HFlowContainer = Kit.flow(items, 8)
	box.alignment = FlowContainer.ALIGNMENT_BEGIN
	return box


static func of(done: float, total: float) -> String:
	return Ui.t("ui.mandate_progress", [Kit.num(done), Kit.num(total)])


## Like Ui.count, for labels that are rebuilt. `owner` remembers the last value under `key`.
## `pattern` holds one %s.
static func count(
	owner: Object, key: String, label: Label, value: float, pattern: String = "%s"
) -> void:
	var seen: Dictionary = owner.get_meta("counts", {})
	var before: float = float(seen.get(key, value))
	seen[key] = value
	owner.set_meta("counts", seen)
	label.text = pattern % Kit.num(value)
	label.accessibility_name = label.text
	if is_equal_approx(before, value):
		return
	label.ready.connect(_after_ceremony.bind(label, before, value, pattern), CONNECT_ONE_SHOT)


## Holds the old number while a ceremony covers it, so the count is seen.
static func _after_ceremony(label: Label, before: float, value: float, pattern: String) -> void:
	await label.get_tree().process_frame
	while is_instance_valid(label) and CeremonyDirector.main != null:
		if not CeremonyDirector.main.busy():
			break
		label.text = pattern % Kit.num(before)
		await CeremonyDirector.main.finished
	if is_instance_valid(label) and label.is_inside_tree():
		Feel.count_up(label, before, value, pattern)
		Feel.punch(label)


## A Ui.stat row whose number counts across rebuilds.
static func stat(
	owner: Object, key: String, mark: String, title: String, value: float, shape: String = "%s"
) -> HBoxContainer:
	var row: HBoxContainer = Ui.stat(mark, title, "")
	count(owner, key, Ui.text_of(row), value, shape)
	return row


## Remembers numbers for as long as this game runs, for totals that grow between visits.
static func memory() -> Object:
	return Game.sim


## Punches `node` when `mark` differs from what it showed before the rebuild.
static func notice(owner: Object, key: String, node: Control, mark: String) -> void:
	var seen: Dictionary = owner.get_meta("marks", {})
	var before: String = str(seen.get(key, mark))
	seen[key] = mark
	owner.set_meta("marks", seen)
	if before != mark:
		node.ready.connect(func() -> void: Feel.punch(node, 1.3, 0.35), CONNECT_ONE_SHOT)


## Turns a two-slot string such as "%s of %s" into a pattern with one open slot.
static func pattern(key: String, rest: String, second: bool = false) -> String:
	return Ui.t(key, [rest, "%s"] if second else ["%s", rest])


## A bar that eases from the value it showed before the rebuild.
static func bar(
	owner: Object, key: String, kind: String, ratio: float, height: float = 0.0
) -> ProgressBarFancy:
	var seen: Dictionary = owner.get_meta("counts", {})
	var before: float = float(seen.get(key, ratio))
	seen[key] = ratio
	owner.set_meta("counts", seen)
	var node: ProgressBarFancy = Ui.bar(kind, before, height)
	node.show_ratio(ratio)
	return node


## Counts a slot's stack from what it held before the rebuild.
static func slot_count(owner: Object, key: String, node: RarityFrame, amount: float) -> void:
	var seen: Dictionary = owner.get_meta("counts", {})
	var before: float = float(seen.get(key, amount))
	seen[key] = amount
	owner.set_meta("counts", seen)
	if is_equal_approx(before, amount):
		return
	node.ready.connect(
		func() -> void:
			if amount > 1.0:
				Feel.count_up(node.count_node, before, amount)
			Feel.punch(node),
		CONNECT_ONE_SHOT
	)
