extends ScrollContainer

## Lists every enemy in data so a duel can start from Training Grounds.

signal fight_requested(enemy_id: String)
signal closed

var _column: VBoxContainer


func _ready() -> void:
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_column = VBoxContainer.new()
	_column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_column.add_theme_constant_override("separation", 10)
	add_child(_column)
	_column.add_child(InkTheme.label(tr("ui.training"), Settings.font_size(48), InkTheme.INK, true))
	_column.add_child(
		InkTheme.label(tr("ui.training_body"), Settings.font_size(32), InkTheme.INK_SOFT)
	)
	var ids: Array[String] = []
	for enemy_id: String in Game.content.enemies.keys():
		ids.append(enemy_id)
	ids.sort_custom(_by_tier)
	for enemy_id: String in ids:
		var enemy: Dictionary = Game.content.enemies[enemy_id]
		var boss: String = tr("ui.boss") if bool(enemy.get("boss", false)) else tr("ui.hunt")
		var realm_key: String = Game.content.realm_name_key(str(enemy.get("realm_id", "")))
		var label: String = (
			"%s  %s  %s  %s"
			% [
				tr(str(enemy.get("name_key", enemy_id))),
				InkTheme.element_glyph(str(enemy.get("element", ""))),
				tr(realm_key),
				boss,
			]
		)
		var button: Button = InkTheme.button(label)
		button.pressed.connect(_on_fight.bind(enemy_id))
		_column.add_child(button)
	var back: Button = InkTheme.button(tr("ui.back"))
	back.pressed.connect(func() -> void: closed.emit())
	_column.add_child(back)


func _by_tier(left_id: String, right_id: String) -> bool:
	var left: Dictionary = Game.content.enemies[left_id]
	var right: Dictionary = Game.content.enemies[right_id]
	var left_tier: int = int(left.get("tier", 0))
	var right_tier: int = int(right.get("tier", 0))
	if left_tier != right_tier:
		return left_tier < right_tier
	return left_id < right_id


func _on_fight(enemy_id: String) -> void:
	fight_requested.emit(enemy_id)
