extends PanelContainer

## Alchemy sheet: recipes, furnace timer, toxicity preview.

signal closed

var _body: Label
var _list: VBoxContainer
var _error_key: String = ""


func _ready() -> void:
	visible = false
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var pad: MarginContainer = MarginContainer.new()
	pad.add_theme_constant_override("margin_left", 36)
	pad.add_theme_constant_override("margin_right", 36)
	pad.add_theme_constant_override("margin_top", 48)
	pad.add_theme_constant_override("margin_bottom", 140)
	add_child(pad)
	var column: VBoxContainer = VBoxContainer.new()
	column.add_theme_constant_override("separation", 10)
	pad.add_child(column)
	column.add_child(InkTheme.label(tr("ui.alchemy"), 44, InkTheme.INK, true))
	_body = InkTheme.label("", 32, InkTheme.INK)
	column.add_child(_body)
	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	column.add_child(scroll)
	_list = VBoxContainer.new()
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list.add_theme_constant_override("separation", 8)
	scroll.add_child(_list)
	var close_btn: Button = InkTheme.button(tr("ui.close"))
	close_btn.pressed.connect(_close)
	column.add_child(close_btn)


func open() -> void:
	visible = true
	_error_key = ""
	refresh()


func refresh() -> void:
	if Game.sim == null:
		return
	var state: GameState = Game.sim.state
	var furnace: String = tr("ui.furnace_idle")
	if state.furnace_recipe != "":
		furnace = "%s %s" % [tr("ui.furnace_left"), LocaleText.countdown(state.furnace_left_s)]
	if _error_key != "":
		furnace = tr(_error_key)
	_body.text = ("%s %s\n%s" % [tr("ui.toxicity"), NumberFormat.format(state.toxicity), furnace])
	if _list.get_child_count() > 0:
		return
	for recipe_id: String in Game.content.recipes.keys():
		var recipe: Dictionary = Game.content.recipes.get(recipe_id, {})
		var button: Button = InkTheme.button(
			"%s  %s" % [tr(str(recipe.get("name_key", recipe_id))), tr("ui.brew")]
		)
		button.pressed.connect(_brew.bind(recipe_id))
		_list.add_child(button)


func _brew(recipe_id: String) -> void:
	var result: SimResult = Game.send(SimCommand.new("brew", {"recipe_id": recipe_id}))
	_error_key = "" if result.ok else result.error_key
	if result.ok:
		Audio.play_ui("furnace")
	refresh()


func _close() -> void:
	visible = false
	closed.emit()
