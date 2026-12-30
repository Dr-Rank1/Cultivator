class_name RewardRow
extends PanelContainer

## List row: icon, title and one line, reward, action.

var lead: Control
var title_node: Label
var note_node: Label
var action: FeelButton
var body: HBoxContainer
var text_box: VBoxContainer


func _init(lead_node: Control = null, title: String = "", note: String = "") -> void:
	theme_type_variation = "RowCard"
	custom_minimum_size.y = Tokens.px("row")
	mouse_filter = Control.MOUSE_FILTER_PASS
	lead = lead_node
	title_node = Kit.label(title)
	note_node = Kit.label(note, "LabelCaption")
	note_node.visible = note != ""
	text_box = Kit.col([title_node, note_node], 4)
	text_box.alignment = BoxContainer.ALIGNMENT_CENTER
	body = Kit.row()
	if lead != null:
		lead.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		body.add_child(lead)
	body.add_child(text_box)
	add_child(body)


static func of(
	glyph_name: String, title: String, note: String = "", tone: String = "gold"
) -> RewardRow:
	return RewardRow.new(Kit.glyph(glyph_name, 72, Tokens.c(tone)), title, note)


func reward(glyph_name: String, text: String, tone: String = "") -> RewardRow:
	var node: PanelContainer = Kit.chip(text, glyph_name, tone)
	if Settings.large_text:
		node.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		text_box.add_child(node)
	else:
		body.add_child(node)
	return self


func act(text: String, on_press: Callable, kind: String = "ButtonSecondary") -> RewardRow:
	action = Kit.button(text, on_press, kind)
	action.custom_minimum_size.x = 176
	action.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	action.set_meta("base_font", Tokens.font("body"))
	action.add_theme_font_size_override("font_size", Settings.font_size(Tokens.font("body")))
	if kind == "ButtonClaim":
		action.cue = "claim"
		action.acted.connect(
			func() -> void: Feel.burst(action.get_global_rect().get_center(), Tokens.c("gold"), 20)
		)
		action.set_dot(1)
	body.add_child(action)
	return self


func done() -> RewardRow:
	body.add_child(SealStamp.new("check", "jade", 72))
	modulate.a = 0.6
	return self


func locked(why: String) -> RewardRow:
	note_node.text = why
	note_node.visible = true
	body.add_child(Kit.glyph("lock", 48, Tokens.c("text-muted")))
	if lead != null:
		lead.modulate.a = Tokens.px("dim")
	return self


func picked(on: bool = true) -> RewardRow:
	theme_type_variation = "RowCardOn" if on else "RowCard"
	return self
