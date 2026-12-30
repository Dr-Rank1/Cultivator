extends Control

## An encounter: speaker portrait, a short balloon, and choices with their consequences.

const LOOKS: Dictionary = {
	"karma": ["seal_yinyang", "ui.karma"],
	"dao_heart": ["seal_lotus", "ui.dao_heart"],
	"insight": ["insight", "item.insight"],
	"years": ["hourglass", "ui.lifespan"],
	"fight": ["attack", "ui.fight"],
	"technique": ["techniques", "ui.ev_technique"],
	"item": ["treasure", "ui.ev_item"],
}

var event_id: String = ""
var path: String = ""
var _host: DialogueHost
var _res: Resource
var _next: String = ""
var _face: Control
var _speaker: String = ""
var _who: Label
var _text: Label
var _gains: HFlowContainer
var _choices: VBoxContainer
var _typing: Tween
var _busy: bool = false
var _choosing: bool = false


func _ready() -> void:
	Kit.fill(self)
	z_index = 5
	mouse_filter = Control.MOUSE_FILTER_STOP
	_host = DialogueHost.new()
	add_child(_host)
	_host.bind(Game.sim.state, Game.content)
	var region: String = EventInfo.region(Game.content, event_id)
	var art: Texture2D = Look.night(region) if region != "" else null
	if art != null:
		add_child(Ui.cover(art))
	add_child(Ui.veil(Tokens.c("ink-night", 0.3 if art != null else 0.8)))
	add_child(Ui.fade(Tokens.c("ink-night"), 0.3, 0.75))
	_face = Ui.area()
	_face.custom_minimum_size.y = 240
	_face.resized.connect(_fit_face)
	_who = Kit.label("", "LabelInkHeading")
	_text = Kit.label("", "LabelInk")
	_text.visible_characters_behavior = TextServer.VC_CHARS_AFTER_SHAPING
	_text.custom_minimum_size.y = 144
	_text.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	_gains = Kit.flow([], 8)
	_choices = Kit.col([], 16)
	var balloon: FeelButton = Ui.tap(
		Kit.panel("PanelScroll", Kit.col([_who, _text], 12)), tr("ui.dialogue_skip"), _reveal
	)
	balloon.cue = ""
	var sheet: PanelContainer = Kit.panel(
		"SheetPanel", Kit.col([balloon, _gains, Kit.pad(_choices, 0, 8, 16)], 24)
	)
	var key: String = "event." + event_id
	var title: String = tr(key) if tr(key) != key else Look.named(Game.content.regions, region)
	var head: HBoxContainer = Kit.row(
		[SealStamp.new(Look.glyph("fate"), "red", 72), Ui.scrim(title, "LabelHeading")], 16, true
	)
	head.visible = title != ""
	add_child(Kit.fill(Kit.col([Kit.pad(head, 32, 96), _face, sheet], 24)))
	Feel.pop_in(sheet)
	_res = load(path) if ResourceLoader.exists(path) else null
	if _res == null and FileAccess.file_exists(path):
		_res = _host.manager.call("create_resource_from_text", FileAccess.get_file_as_string(path))
	if _res == null:
		_close.call_deferred()
	else:
		_advance("start")


func _advance(key: String) -> void:
	if _busy:
		return
	_busy = true
	var before: Dictionary = EventInfo.snapshot(Game.sim.state)
	_host.api.last_item = ""
	var line: Variant = await _host.next_line(_res, key)
	if not is_inside_tree():
		return
	_busy = false
	var changed: Array[Dictionary] = EventInfo.changes(before, _host.api)
	for effect: Dictionary in changed:
		if effect["kind"] == "technique":
			Nav.celebrate(Moments.learned(effect["id"]))
	if line == null:
		_close()
		return
	_show(line, changed)


func _show(line: Variant, changed: Array[Dictionary]) -> void:
	_next = str(line.get("next_id"))
	var who: String = str(line.get("character")).to_lower()
	if who == "":
		who = "narrator"
	if who != _speaker:
		_speaker = who
		_show_face(who)
	Ui.set_text(_who, tr("speaker." + who))
	Ui.set_text(_text, _words(line))
	_type()
	Kit.clear(_gains)
	for effect: Dictionary in changed:
		var chip: PanelContainer = _chip(effect, true)
		_gains.add_child(chip)
		Feel.pop_in(chip, 0.1 * _gains.get_child_count())
	_gains.visible = not changed.is_empty()
	if not changed.is_empty():
		Feel.cue("claim" if EventInfo.good(changed[0]) else "deny")
	Kit.clear(_choices)
	_choosing = false
	for reply: Variant in line.get("responses"):
		if reply != null and bool(reply.get("is_allowed")):
			_choosing = true
			_choices.add_child(_choice(reply))
	if not _choosing:
		var fight: bool = _host.api.pending_fight != ""
		_choices.add_child(
			Ui.primary(tr("ui.fight" if fight else "ui.dialogue_continue"), _advance.bind(_next))
		)


func _show_face(who: String) -> void:
	Kit.clear(_face)
	var mid: Vector2 = Vector2(0.5, 0.5)
	_face.add_child(Kit.pin(Kit.glow(Tokens.c("gold", 0.4)), mid, Vector2(1000, 1000)))
	var runes: TextureRect = Kit.picture(Kit.tex("runes"))
	runes.self_modulate = Tokens.c("gold", 0.45)
	_face.add_child(Kit.pin(runes, mid, Vector2(860, 860)))
	Ui.spin(runes, 40.0)
	var face: PanelContainer = Ui.portrait(ArtCatalog.speaker_portrait(who), 520)
	_face.add_child(Kit.pin(face, mid, Vector2(560, 560)))
	_fit_face()
	Feel.pop_in(face)


func _fit_face() -> void:
	var k: float = clampf(_face.size.y / 600.0, 0.4, 1.2)
	for node: Control in _face.get_children():
		node.pivot_offset = node.get_combined_minimum_size().max(node.size) * 0.5
		node.scale = Vector2(k, k)


func _words(line: Variant) -> String:
	var key: String = str(line.get("static_id"))
	return tr(key) if key != "" else str(line.get("text"))


func _choice(reply: Variant) -> FeelButton:
	var next: String = str(reply.get("next_id"))
	var words: String = _words(reply)
	var chips: HFlowContainer = Kit.flow([], 8)
	chips.alignment = FlowContainer.ALIGNMENT_BEGIN
	for effect: Dictionary in EventInfo.ahead(_res.get("lines"), next):
		chips.add_child(_chip(effect, false))
	var text: VBoxContainer = Kit.col([Kit.label(words), chips], 12)
	text.alignment = BoxContainer.ALIGNMENT_CENTER
	var card: PanelContainer = Kit.panel(
		"RowCard", Kit.row([text, Kit.glyph("next", 48, Tokens.c("gold"))])
	)
	card.custom_minimum_size.y = 144
	return Ui.tap(card, words, _advance.bind(next))


func _chip(effect: Dictionary, exact: bool) -> PanelContainer:
	var kind: String = effect["kind"]
	var look: Array = LOOKS[kind]
	var glyph: String = look[0]
	var words: String = tr(look[1])
	var amount: float = effect["amount"]
	var up: bool = EventInfo.good(effect)
	if kind == "item":
		glyph = Look.icon(effect["id"])
		words = Look.item_name(effect["id"])
	elif exact and kind == "fight":
		words = tr("enemy." + str(effect["id"]))
	elif exact and kind == "technique":
		words = Look.item_name(effect["id"])
	if exact and amount != 0.0:
		var shown: String = (
			Look.years(absf(amount)) if kind == "years" else Kit.num(snappedf(absf(amount), 0.1))
		)
		words = "%s %s%s" % [words, "+" if up else "-", shown]
	elif amount != 0.0 and kind != "item":
		words = "%s %s" % [words, "+" if up else "-"]
	return Kit.chip(words, glyph, "Jade" if up else "Red")


func _type() -> void:
	if _typing != null:
		_typing.kill()
	_text.visible_ratio = 1.0
	if Feel.calm():
		return
	_typing = Ui.tween(_text)
	(
		_typing
		. tween_property(_text, "visible_ratio", 1.0, _text.text.length() / Look.tune("type_speed"))
		. from(0.0)
	)


func _reveal() -> void:
	if _typing != null:
		_typing.kill()
	_text.visible_ratio = 1.0


func _close() -> void:
	Nav.call_shell("event_over")


func back() -> void:
	if _choosing:
		Feel.toast(tr("ui.ev_choose"), "info")
	else:
		_advance(_next)
