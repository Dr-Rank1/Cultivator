extends Control

## Portrait duel. Reads CombatState and sends commands.

var sim: CombatSim
var arena: Arena
var guard: FeelButton
var _foe_bar: ProgressBarFancy
var _foe_hp: Label
var _foe_tags: HBoxContainer
var _my_bar: ProgressBarFancy
var _my_hp: Label
var _qi_bar: ProgressBarFancy
var _qi: Label
var _my_tags: HBoxContainer
var _intent: PanelContainer
var _chain: ChainPips
var _tokens: Array[TechToken] = []
var _quick: FeelButton
var _quick_n: Label
var _dodge: FeelButton
var _dodge_ring: Ring
var _auto: FeelButton
var _flee: FeelButton
var _tint: ColorRect
var _guard_glow: TextureRect
var _seen: Dictionary = {}
var _press: int = 0
var _over: bool = false


func _ready() -> void:
	Kit.fill(self)
	sim = Game.combat
	var s: CombatState = sim.state
	var foe: Dictionary = Game.content.enemies.get(s.enemy_id, {})
	_tint = DuelCards.scenery(self, str(foe.get("realm_id", "")))
	var col: VBoxContainer = Kit.col([], 12)
	var safe: MarginContainer = Kit.pad(Kit.pad(col, 32, 24, 32))
	add_child(Kit.fill(safe))
	ShellFlow.inset(self, safe)
	_build_foe(col, s)
	arena = Arena.new(sim)
	col.add_child(arena)
	_build_me(col, s)
	_build_controls(col, s)
	_remember()
	_announce()
	_refresh()
	if s.tick > 0:
		_resume(s)
	elif CombatInfo.is_boss(Game.content, s.enemy_id):
		DuelCards.boss(self, s.enemy_id)


## A duel kept from an earlier session waits on the pause sheet.
func _resume(s: CombatState) -> void:
	_auto.select(Game.combat_auto)
	if s.phase > 1:
		arena.enrage()
		_tint.color.a = minf(0.2 * (s.phase - 1), 0.5)
	if s.outcome == "ongoing":
		back.call_deferred()


func _build_foe(col: VBoxContainer, s: CombatState) -> void:
	var title: Label = Kit.label(tr("enemy." + s.enemy_id), "LabelHeading")
	_foe_tags = Kit.row([], 8)
	var row: Array = DuelCards.bar_row("heart", "cinnabar-text", "BarHP", 48)
	_foe_bar = row[1]
	_foe_hp = row[2]
	col.add_child(
		Kit.panel(
			"PanelLacquer",
			Kit.col([Kit.row([ElementGlyph.new(s.enemy.element, 56), title, _foe_tags]), row[0]], 8)
		)
	)
	_intent = Kit.chip("", "attack", "Red")
	_intent.custom_minimum_size.y = 72
	var words: Label = Ui.text_of(_intent)
	words.set_meta("base_font", Tokens.font("body"))
	words.add_theme_font_size_override("font_size", Settings.font_size(Tokens.font("body")))
	(_intent.get_child(0).get_child(0) as Control).custom_minimum_size = Vector2(44, 44)
	col.add_child(_intent)


func _build_me(col: VBoxContainer, s: CombatState) -> void:
	_my_tags = Kit.row([], 8, true)
	_my_tags.custom_minimum_size.y = 56
	col.add_child(_my_tags)
	var hp: Array = DuelCards.bar_row("heart", "cinnabar-text", "BarHP", 40)
	_my_bar = hp[1]
	_my_hp = hp[2]
	var qi: Array = DuelCards.bar_row("cultivate", "jade", "BarQi", 32)
	_qi_bar = qi[1]
	_qi = qi[2]
	col.add_child(hp[0])
	col.add_child(qi[0])
	_chain = ChainPips.new()
	col.add_child(_chain)
	var count: int = s.player.loadout.size()
	var grid: GridContainer = Kit.grid(3 if count in [5, 6] else 4, 16)
	var side: float = 144.0 if count > 4 else 176.0
	for id: String in s.player.loadout:
		var token: TechToken = TechToken.new(id, side, _cast)
		_tokens.append(token)
		grid.add_child(token)
	col.add_child(Kit.pad(grid, 0, 12, 12))


func _build_controls(col: VBoxContainer, s: CombatState) -> void:
	_dodge = DuelCards.round_btn("dodge", "ui.dodge", _on_dodge)
	_dodge_ring = Ring.new(Tokens.c("azure-text"), 6)
	_dodge_ring.track = false
	_dodge.face.add_child(_dodge_ring)
	_quick = DuelCards.round_btn("pill", "item.heal_pill", _on_quick)
	_quick_n = Kit.line("", "LabelScene")
	_quick_n.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_quick_n.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	_quick.add_child(Kit.fill(_quick_n))
	guard = Ui.primary(tr("ui.guard"), Callable())
	guard.cue = ""
	guard.button_down.connect(_guard_down)
	guard.button_up.connect(_guard_up)
	_guard_glow = Kit.glow(Tokens.c("gold", 0.9))
	_guard_glow.show_behind_parent = true
	_guard_glow.visible = false
	guard.add_child(Kit.fill(_guard_glow, -60))
	_auto = DuelCards.round_btn("auto", "ui.auto", _on_auto)
	_auto.cue = "toggle"
	_flee = DuelCards.round_btn("flee", "ui.flee", Game.send_combat.bind("flee", {}))
	_flee.visible = s.can_flee
	var pause: FeelButton = DuelCards.round_btn("pause", "ui.pause", back)
	col.add_child(Kit.pad(Kit.row([_dodge, _quick, guard, _auto, pause], 12), 0, 16, 8))
	col.add_child(Kit.label(tr("ui.combat_hint"), "LabelCaption", true))
	arena.add_child(Kit.pin(_flee, Vector2(1, 1), Vector2(104, 104), Vector2(-52, -52)))


func _remember() -> void:
	var s: CombatState = sim.state
	(
		_seen
		. merge(
			{
				"me": s.player.hp,
				"foe": s.enemy.hp,
				"n": s.intent_count,
				"phase": s.phase,
				"intent": sim.current_intent(),
				"stagger": s.enemy.staggered,
			},
			true
		)
	)


func _announce() -> void:
	var intent: Dictionary = sim.current_intent()
	var kind: String = CombatInfo.intent_kind(intent)
	arena.announce(kind)
	var harm: bool = CombatInfo.harms(kind)
	_intent.theme_type_variation = "ChipRed" if harm else "ChipJade"
	var text: Label = Ui.text_of(_intent)
	text.theme_type_variation = "LabelChipBad" if harm else "LabelChipGood"
	var icon: TextureRect = _intent.get_child(0).get_child(0)
	icon.texture = Kit.icon(str(Look.of("intents", kind, "attack")))
	icon.self_modulate = Tokens.c("cinnabar-text" if harm else "jade")
	Ui.set_text(_intent, "%s · %s" % [tr("intent." + sim.state.intent_id), tr("move." + kind)])


func _process(_delta: float) -> void:
	if _over or Game.combat == null:
		return
	_watch()
	_refresh()
	if sim.state.outcome != "ongoing":
		_finish()


func _watch() -> void:
	var s: CombatState = sim.state
	var dealt: float = float(_seen["foe"]) - s.enemy.hp
	if dealt > 0.5:
		var el: String = s.player.last_element if s.player.last_element != "" else s.player.element
		var share: float = CombatInfo.ratio(dealt, s.enemy.max_hp)
		var strong: bool = (
			share >= Look.tune("heavy_hit") * 0.5
			and (CombatInfo.overcomes(el, s.enemy.element) or share >= Look.tune("heavy_hit") * 2.0)
		)
		arena.strike(el, dealt, share, strong)
	var taken: float = float(_seen["me"]) - s.player.hp
	if taken > 0.5:
		arena.hurt(taken, CombatInfo.ratio(taken, s.player.max_hp))
	elif taken < -0.5:
		arena.callout("+" + Kit.num(roundf(-taken)), "jade")
	if s.intent_count != int(_seen["n"]):
		match CombatInfo.met(sim, _seen["intent"]):
			"parry":
				Feel.parry()
				Audio.play_ui("parry")
				Feel.hit_stop(90)
				arena.callout(tr("ui.perfect_parry"), "gold", true)
			"dodge":
				arena.callout(tr("ui.dodged"), "azure-text")
			"guard":
				arena.callout(tr("ui.guarded"), "text-light")
		_announce()
	if s.phase != int(_seen["phase"]):
		arena.enrage()
		arena.callout("%s %s" % [tr("ui.phase"), Kit.num(s.phase)], "cinnabar-text", true)
		Ui.tween(_tint).tween_property(_tint, "color:a", minf(0.2 * (s.phase - 1), 0.5), 0.8)
		Feel.shake(16.0)
	_remember()


func _refresh() -> void:
	var s: CombatState = sim.state
	var p: CombatActor = s.player
	var e: CombatActor = s.enemy
	_foe_bar.show_ratio(
		CombatInfo.ratio(e.hp, e.max_hp), false, CombatInfo.ratio(e.shield, e.max_hp)
	)
	_my_bar.show_ratio(
		CombatInfo.ratio(p.hp, p.max_hp), false, CombatInfo.ratio(p.shield, p.max_hp)
	)
	_qi_bar.show_ratio(CombatInfo.ratio(p.qi, p.max_qi))
	if int(_seen.get("tick", -1)) != s.tick or p.qi != float(_seen.get("qi", -1.0)):
		_seen["tick"] = s.tick
		_seen["qi"] = p.qi
		Ui.set_text(_foe_hp, "%s / %s" % [Kit.num(ceilf(e.hp)), Kit.num(roundf(e.max_hp))])
		Ui.set_text(_my_hp, "%s / %s" % [Kit.num(ceilf(p.hp)), Kit.num(roundf(p.max_hp))])
		Ui.set_text(_qi, "%s / %s" % [Kit.num(floorf(p.qi)), Kit.num(roundf(p.max_qi))])
		_chain.show_chain(CombatInfo.chain(p, Game.content), p.resonance)
		DuelCards.tags(_foe_tags, e)
		DuelCards.tags(_my_tags, p)
		for token: TechToken in _tokens:
			token.refresh(sim)
		DuelCards.quick(_quick, _quick_n)
	_dodge_ring.show_ratio(CombatInfo.ratio(p.dodge_cd, sim.tune().dodge_cd))
	var open: bool = CombatInfo.parry_open(sim) and CombatInfo.harms(arena.kind)
	_guard_glow.visible = open or p.guarding
	guard.say(tr("ui.parry_now" if open else ("ui.guarding" if p.guarding else "ui.guard")))


func _cast(id: String) -> void:
	Game.send_combat("cast", {"technique_id": id})


func _guard_down() -> void:
	_press = Time.get_ticks_msec()
	Game.send_combat("guard_on")
	Audio.play_ui("guard")
	Game.send(SimCommand.new("mandate_note", {"kind": "guard"}))
	Game.send(SimCommand.new("tutorial_advance", {"step_id": "guard"}))


func _guard_up() -> void:
	Game.send_combat("guard_off")
	if Time.get_ticks_msec() - _press <= Look.tune("parry_tap_ms"):
		Game.send_combat("parry")


func _on_dodge() -> void:
	if Game.send_combat("dodge").ok:
		Feel.punch(_dodge, 1.2)


func _on_quick() -> void:
	var item: String = Consumables.quick_item(Game.sim.state, Game.content)
	if Game.sim.use_in_combat(Game.combat, item).ok:
		Audio.play_ui("pill")
		_seen["tick"] = -1


func _on_auto() -> void:
	Game.combat_auto = not Game.combat_auto
	_auto.select(Game.combat_auto)
	Feel.toast(tr("ui.auto_on" if Game.combat_auto else "ui.auto_off"), "info")


func back() -> void:
	if not _over and not Game.combat_paused:
		DuelCards.pause(sim.state.can_flee)


func _finish() -> void:
	_over = true
	Game.settle_duel()
	var outcome: String = sim.state.outcome
	if outcome == "victory" and not Feel.calm():
		Ui.tween(arena).tween_property(arena, "modulate:a", 0.0, 0.5)
	await get_tree().create_timer(0.6, true, false, true).timeout
	DuelCards.result(outcome, Game.duel_loot, sim.state.enemy_id)
