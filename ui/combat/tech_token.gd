class_name TechToken
extends VBoxContainer

## Round talisman for one technique, with cost and an ink cooldown sweep.

var id: String
var element: String
var face: FeelButton
var _sweep: Ring
var _glow: TextureRect
var _link: Ring
var _cooling: bool = false
var _state: String = ""


func _init(tech_id: String = "", side: float = 160.0, on_cast: Callable = Callable()) -> void:
	id = tech_id
	element = CombatInfo.element(Game.content, id)
	add_theme_constant_override("separation", 4)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var title: String = Look.item_name(id)
	face = FeelButton.round_icon(Look.tech_icon(id), title, on_cast.bind(id), side, false)
	face.cue = ""
	face.mark.self_modulate = Tokens.element(element)
	_glow = Kit.glow(Tokens.element(element, 0.5))
	_glow.show_behind_parent = true
	face.add_child(Kit.fill(_glow, -side * 0.3))
	Ui.pulse(_glow, 0.3, 1.0)
	_sweep = Ring.new(Tokens.c("ink-night", 0.78), 0)
	_sweep.pie = true
	face.face.add_child(Kit.fill(_sweep, 8))
	_link = Ring.new(Tokens.c("gold"), 6)
	_link.track = false
	_link.show_ratio(1.0)
	face.face.add_child(Kit.fill(_link, -8))
	var pip: PanelContainer = Kit.chip(Kit.num(CombatInfo.cost(Game.content, id)), "", "Jade")
	pip.custom_minimum_size = Vector2(64, 44)
	face.add_child(Kit.pin(pip, Vector2(0.85, 0.85), Vector2(72, 48)))
	add_child(face)
	var label: Label = Kit.label(title, "LabelScene", true)
	label.custom_minimum_size.x = 220
	label.max_lines_visible = 2
	add_child(label)


func refresh(sim: CombatSim) -> void:
	var cd: float = CombatInfo.cooldown(sim, id)
	_sweep.show_ratio(cd)
	var block: String = CombatInfo.cast_block(sim, id)
	var link: bool = block == "" and CombatInfo.next_link(sim.state.player) == element
	var now: String = "%s%s" % [block, link]
	if now == _state:
		return
	_state = now
	face.reason = Ui.t(block)
	_glow.visible = block == ""
	_link.visible = link
	face.mark.modulate.a = 0.35 if block == "ui.tech_no_qi" else 1.0
	if _cooling and cd <= 0.0:
		Feel.punch(face, 1.12)
	_cooling = cd > 0.0
