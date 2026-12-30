class_name DuelCards
extends RefCounted

## Status tags, boss intro, pause, and result for a duel.


static func tags(box: HBoxContainer, actor: CombatActor) -> void:
	var ids: Array[String] = CombatInfo.statuses(actor)
	var key: String = str(ids) + str(actor.shield >= 1.0)
	if str(box.get_meta("key", "")) == key:
		return
	box.set_meta("key", key)
	Kit.clear(box)
	if actor.shield >= 1.0:
		box.add_child(Kit.glyph("guard", 44, Tokens.c("azure-text")))
	for id: String in ids:
		box.add_child(
			Kit.glyph(str(Look.of("status", id, "debuff")), 44, Tokens.c("cinnabar-text"))
		)
	box.accessibility_name = JourneyText.actor_status(actor)


static func boss(host: Control, enemy_id: String) -> void:
	Game.combat_paused = true
	var card: FeelButton = Kit.button("", Callable(), "ButtonBare")
	card.accessibility_name = Ui.t("enemy." + enemy_id)
	host.add_child(Kit.fill(card))
	card.add_child(Ui.veil(Tokens.c("ink-night", 0.97)))
	var seal: SealStamp = SealStamp.new(Look.glyph("demon"), "red", 160)
	var title: Label = Kit.label(Ui.t("enemy." + enemy_id), "LabelCeremony", true)
	title.add_theme_color_override("font_color", Tokens.c("cinnabar-text"))
	var stage: Control = Ui.area(640)
	var mid: Vector2 = Vector2(0.5, 0.5)
	stage.add_child(Kit.pin(Kit.glow(Tokens.c("cinnabar", 0.8)), mid, Vector2(1000, 1000)))
	var runes: TextureRect = Kit.picture(Kit.tex("runes"))
	runes.self_modulate = Tokens.c("cinnabar-text", 0.6)
	stage.add_child(Kit.pin(runes, mid, Vector2(640, 640)))
	Ui.spin(runes, 20.0)
	var foe: TextureRect = Kit.glyph(Look.beast(enemy_id), 0, Tokens.c("cinnabar-text"))
	stage.add_child(Kit.pin(foe, mid, Vector2(460, 460)))
	stage.add_child(Kit.pin(seal, mid, Vector2(160, 160), Vector2(240, 220)))
	var col: VBoxContainer = Kit.col(
		[stage, title, Kit.label(Ui.t("ui.boss_intro"), "LabelMuted", true)], 32
	)
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	card.add_child(Kit.fill(Kit.pad(col, 64)))
	Ui.ignore(col.get_parent())
	seal.stamp()
	Feel.pop_in(title, 0.2)
	Feel.cue("tribulation_gong")
	Feel.thunder()
	Feel.shake(14.0)
	var done: Callable = func() -> void:
		if card.has_meta("done"):
			return
		card.set_meta("done", true)
		Game.combat_paused = false
		Feel.pop_out(card, card.queue_free)
	card.acted.connect(done)
	var tw: Tween = Ui.tween(card)
	tw.tween_interval(Look.tune("boss_intro"))
	tw.tween_callback(done)


static func pause(can_flee: bool) -> void:
	Game.combat_paused = true
	var body: VBoxContainer = SheetHost.main.open(Ui.t("ui.paused"), "pause")
	body.add_child(Ui.note(Ui.t("ui.combat_hint"), true))
	body.add_child(Ui.note(Ui.t("ui.resonance_hint"), true))
	var actions: VBoxContainer = SheetHost.main.actions()
	if can_flee:
		actions.add_child(
			Ui.button(
				Ui.t("ui.flee"),
				func() -> void:
					Nav.close()
					Game.send_combat("flee"),
				"flee",
				"ButtonDanger"
			)
		)
	actions.add_child(Ui.primary(Ui.t("ui.resume"), Nav.close))
	SheetHost.main.changed.connect(func() -> void: Game.combat_paused = false, CONNECT_ONE_SHOT)


static func result(outcome: String, loot: Dictionary, foe: String = "") -> void:
	var director: CeremonyDirector = CeremonyDirector.main
	var done: Callable = func() -> void: Nav.call_shell("fight_over")
	if director == null:
		done.call()
		return
	director.play_first(Moments.duel(outcome, loot, done, foe))
	for id: String in LifeInfo.loot_taught(loot):
		director.play(Moments.learned(id))
	director.hold(false)


static func scenery(host: Control, realm: String) -> ColorRect:
	host.add_child(Ui.cover(Look.night(Look.realm(realm, "bg"))))
	host.add_child(Ui.veil(Tokens.c("ink-night", 0.35)))
	var tint: ColorRect = Ui.veil(Tokens.c("cinnabar-deep", 0.0))
	host.add_child(tint)
	host.add_child(Ui.fade(Tokens.c("ink-night"), 0.4, 0.75))
	var base: ColorRect = Ui.veil(Tokens.c("ink-night"))
	base.anchor_top = 0.75
	host.add_child(base)
	var mist: TextureRect = Kit.picture(Kit.tex("mist"))
	mist.self_modulate = Tokens.c("text-light", 0.2)
	mist.offset_transform_enabled = true
	host.add_child(Kit.pin(mist, Vector2(0.5, 0.45), Vector2(1600, 400)))
	if not Feel.calm():
		Feel.loop(mist, "offset_transform_position:x", -200.0, 200.0, 16.0)
	return tint


static func bar_row(glyph: String, tone: String, kind: String, h: float) -> Array:
	var bar: ProgressBarFancy = Ui.bar(kind, 1.0, h)
	var text: Label = Kit.line("", "LabelScene")
	text.custom_minimum_size.x = 200
	return [Kit.row([Kit.glyph(glyph, 40, Tokens.c(tone)), bar, text], 12), bar, text]


static func round_btn(glyph: String, key: String, on_press: Callable) -> FeelButton:
	var node: FeelButton = FeelButton.round_icon(glyph, Ui.t(key), on_press, 104, false)
	node.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return node


static func quick(node: FeelButton, count: Label) -> void:
	var item: String = Consumables.quick_item(Game.sim.state, Game.content)
	var n: String = Kit.num(ItemBag.count(Game.sim.state, item)) if item != "" else ""
	if item == str(node.get_meta("item", "?")) and count.text == n:
		return
	node.set_meta("item", item)
	count.text = n
	node.block(Ui.t("ui.no_pills") if item == "" else "")
	if item != "":
		node.mark.texture = Kit.icon(Look.icon(item))
		node.accessibility_name = Look.item_name(item)
