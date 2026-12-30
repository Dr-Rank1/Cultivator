class_name TabBarGame
extends PanelContainer

## Five-tab bar with a seal behind the lit tab, locks, and dots.

signal picked(tab_id: String)

var active: String = ""
var tabs: Dictionary = {}
var _row: HBoxContainer


func _init(ids: Array = []) -> void:
	theme_type_variation = "TabStrip"
	custom_minimum_size.y = Tokens.px("tabbar")
	mouse_filter = Control.MOUSE_FILTER_STOP
	_row = Kit.row([], 0)
	add_child(_row)
	for tab_id: String in ids:
		var tab: FeelButton = Kit.button("", picked.emit.bind(tab_id), "TabButton")
		tab.accessibility_name = tr("ui." + tab_id)
		tab.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tab.custom_minimum_size.y = Tokens.px("tabbar") - 16
		var seal: TextureRect = Kit.picture(Kit.tex("tab_on"))
		seal.name = "Seal"
		tab.add_child(Kit.pin(seal, Vector2(0.5, 0), Vector2(92, 92), Vector2(0, 52)))
		var mark: TextureRect = Kit.glyph(tab_id, 0, Tokens.c("text-muted"))
		mark.name = "Mark"
		tab.add_child(Kit.pin(mark, Vector2(0.5, 0), Vector2(60, 60), Vector2(0, 52)))
		var lock: TextureRect = Kit.glyph("lock", 0, Tokens.c("text-light"))
		lock.name = "Lock"
		lock.visible = false
		tab.add_child(Kit.pin(lock, Vector2(0.5, 0), Vector2(32, 32), Vector2(28, 76)))
		var title: Label = Kit.line(tr("ui." + tab_id), "LabelCaption")
		title.name = "Title"
		title.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
		title.grow_vertical = Control.GROW_DIRECTION_BEGIN
		tab.add_child(title)
		tab.dot = RedDot.new()
		Kit.pin(tab.dot, Vector2(0.5, 0), Vector2(48, 48), Vector2(40, 22))
		tab.add_child(tab.dot)
		_row.add_child(tab)
		tabs[tab_id] = tab


func light(tab_id: String) -> void:
	var changed: bool = tab_id != active
	active = tab_id
	for key: String in tabs:
		var tab: FeelButton = tabs[key]
		var on: bool = key == tab_id
		var seal: TextureRect = tab.get_node("Seal")
		seal.visible = on
		(tab.get_node("Mark") as TextureRect).self_modulate = Tokens.c(
			"text-light" if on else "text-muted"
		)
		(tab.get_node("Title") as Label).theme_type_variation = (
			"LabelChipGold" if on else "LabelCaption"
		)
		if on and changed and is_inside_tree():
			Feel.punch(seal, 1.4)


func lock(tab_id: String, why: String) -> void:
	var tab: FeelButton = tabs[tab_id]
	tab.reason = why
	(tab.get_node("Lock") as Control).visible = why != ""
	(tab.get_node("Mark") as Control).modulate.a = Tokens.px("dim") if why != "" else 1.0


func set_dot(tab_id: String, count: int) -> void:
	(tabs[tab_id] as FeelButton).set_dot(count)
