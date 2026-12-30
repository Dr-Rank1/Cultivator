class_name CeremonyStage
extends Control

## The shared stage: veil, hero, title, rewards, and one button.

signal tapped
signal closed

const LIGHT: Array[String] = ["minor", "rank", "achievement", "intro"]
const MUTED: Array[String] = ["defeat", "wounded"]

var spec: Dictionary
var kind: String
var tier: String
var skipped: bool = false
var veil: ColorRect
var hero: Control
var glow: TextureRect
var figure: Control
var title: Label
var sub: Label
var rewards: VBoxContainer
var action: FeelButton
var seal: SealStamp
var counters: Array[Array] = []
var _shown: bool = false
var _fades: Array[Tween] = []


func _init(data: Dictionary = {}) -> void:
	spec = data
	kind = str(spec.get("kind", "loot"))
	tier = str(spec.get("tier", Look.best_tier(spec.get("items", {}))))


func _ready() -> void:
	Kit.fill(self)
	mouse_filter = Control.MOUSE_FILTER_STOP
	gui_input.connect(_on_input)
	veil = Ui.veil(Tokens.c("ink-night", 0.96 if auto_close() else 0.97))
	add_child(veil)
	hero = Ui.area()
	glow = Kit.glow(tone(0.55))
	hero.add_child(Kit.pin(glow, Vector2(0.5, 0.5), Vector2(900, 900)))
	title = Kit.label(str(spec.get("title", "")), "LabelCeremony", true)
	title.add_theme_color_override("font_outline_color", Tokens.c("ink-night"))
	title.add_theme_constant_override("outline_size", 16)
	if kind in MUTED:
		title.add_theme_color_override("font_color", Tokens.c("text-muted"))
	sub = Kit.label(str(spec.get("sub", "")), "LabelMuted", true)
	sub.visible = sub.text != ""
	rewards = Kit.col([], 16)
	action = Kit.primary(str(spec.get("action", tr("ui.continue"))), closed.emit)
	hero.size_flags_stretch_ratio = 100.0
	var column: VBoxContainer = Kit.col([Kit.spacer(), hero, title, sub, rewards, Kit.spacer()], 16)
	if auto_close():
		action.free()
		action = null
	else:
		column.add_child(Kit.pad(action, 120, 16, 64))
	var frame: Control = Kit.fill(Kit.pad(column, 48, 96, 48))
	Ui.ignore(frame)
	if action != null:
		action.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(frame)
	CeremonyLooks.build(self)
	rewards.visible = rewards.get_child_count() > 0
	hero.resized.connect(_fit)
	for node: CanvasItem in [title, sub, rewards]:
		node.modulate.a = 0.0
	if action != null:
		action.modulate.a = 0.0
		action.mouse_filter = Control.MOUSE_FILTER_IGNORE


## Caps the hero so the title sits close beneath it and the pair stays centered.
func _fit() -> void:
	var cap: float = Look.tune("hero_max")
	if hero.size.y > cap + 8.0:
		hero.custom_minimum_size.y = cap
		hero.size_flags_vertical = Control.SIZE_SHRINK_CENTER


func auto_close() -> bool:
	return kind in LIGHT


func tone(alpha: float = 1.0) -> Color:
	if kind in MUTED:
		return Tokens.c("text-muted", alpha * 0.5)
	if kind in ["loot", "chest", "technique"]:
		return Tokens.tier_color(tier, alpha)
	return Tokens.c("gold", alpha)


func center() -> Vector2:
	return hero.get_global_rect().get_center()


## Runs one beat and returns how long it lasts.
func enter(beat: String) -> float:
	var time: float = float(Tokens.table("beats").get(beat, 0.3))
	match beat:
		"anticipation":
			_anticipate(time)
		"impact":
			_impact()
		"reveal":
			time = maxf(time, Tokens.tier_value("rarity_time", tier) * 0.8)
			_reveal(time)
		"reward":
			_reward()
			if auto_close():
				time = Look.tune("minor_hold" if kind == "minor" else "banner_hold")
		"settle":
			Ui.tween(self).tween_property(self, "modulate:a", 0.0, time)
			if not (spec.get("items", {}) as Dictionary).is_empty():
				Nav.call_shell("fly_to_bag")
	return time


func _anticipate(time: float) -> void:
	Feel.beat.emit("anticipation")
	Feel.cue("thunder" if kind in ["major", "intro"] else "sheet_open")
	veil.modulate.a = 0.0
	_fade(veil, 1.0, time)
	glow.modulate.a = 0.0
	_fade(glow, 0.6, time)
	if figure != null:
		figure.modulate.a = 0.0
		var tw: Tween = Ui.tween(figure).set_parallel()
		_fades.append(tw)
		tw.tween_property(figure, "modulate:a", 0.5, time)
		if not Feel.calm():
			figure.offset_transform_enabled = true
			figure.offset_transform_scale = Vector2(0.8, 0.8)
			tw.tween_property(figure, "offset_transform_scale", Vector2(0.9, 0.9), time)
	CeremonyLooks.anticipate(self, time)


func _impact() -> void:
	if kind in MUTED:
		Feel.beat.emit("impact")
		Feel.cue("deny")
		Feel.buzz("hit")
	elif kind in ["major", "ascension", "rebirth"]:
		Feel.ceremony_beat("impact")
		var before: Control = Feel.shake_target
		Feel.shake_target = self
		Feel.shake(24.0)
		Feel.shake_target = before
	else:
		Feel.beat.emit("impact")
		Feel.cue("tribulation_gong" if kind == "intro" else "breakthrough_hit")
		Feel.buzz("rare")
		Feel.flash(tone(0.25))
	if kind not in MUTED:
		var amount: int = int(Tokens.tier_value("rarity_burst", tier))
		Feel.burst(center(), tone(), 60 if kind in ["major", "ascension"] else amount)
	if seal != null:
		seal.visible = true
		seal.stamp()


func _reveal(time: float) -> void:
	_shown = true
	Feel.beat.emit("reveal")
	if kind in ["loot", "chest", "technique", "victory"]:
		Feel.cue("rare_" + tier)
	elif kind not in MUTED:
		Feel.cue("level_up")
	_show_all()
	if figure != null:
		Feel.punch(figure, Tokens.t("reveal_from"), time)
	Feel.pop_in(title)
	Feel.pop_in(sub, 0.1)
	CeremonyLooks.reveal(self, time)


func _fade(node: CanvasItem, to: float, time: float) -> void:
	var tw: Tween = Ui.tween(node)
	tw.tween_property(node, "modulate:a", to, time)
	_fades.append(tw)


func _show_all() -> void:
	for tw: Tween in _fades:
		tw.kill()
	_fades.clear()
	veil.modulate.a = 1.0
	glow.modulate.a = 1.0
	if figure != null:
		figure.modulate.a = 1.0
		figure.offset_transform_scale = Vector2.ONE
		figure.offset_transform_position = Vector2.ZERO
	if seal != null:
		seal.visible = true
	title.modulate.a = 1.0
	sub.modulate.a = 1.0
	CeremonyLooks.settle_in(self)


func _reward() -> void:
	if not _shown:
		_shown = true
		Feel.cue("deny" if kind in MUTED else "rare_" + tier)
	_show_all()
	Feel.beat.emit("reward")
	if kind not in MUTED and rewards.get_child_count() > 0:
		Feel.cue("claim")
		Feel.buzz("claim")
	rewards.modulate.a = 1.0
	for row: Array in counters:
		Feel.count_up(row[0], row[1], row[2], row[3])
	CeremonyLooks.reward(self)
	if action != null:
		action.mouse_filter = Control.MOUSE_FILTER_STOP
		Feel.pop_in(action)


func _on_input(event: InputEvent) -> void:
	var tap: InputEventMouseButton = event as InputEventMouseButton
	if tap != null and tap.pressed and tap.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		tapped.emit()
