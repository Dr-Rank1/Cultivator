extends PanelContainer

## Alchemy sheet: recipes, furnace timer, toxicity preview.

signal closed

var _body: Label
var _list: VBoxContainer
var _error_key: String = ""
var _buttons: Dictionary[String, Button] = {}
var _stamp: String = ""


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
		if state.furnace_quality != "":
			furnace = tr("ui.furnace_quality") % [furnace, tr("quality.%s" % state.furnace_quality)]
	if _error_key != "":
		furnace = tr(_error_key)
	_body.text = ("%s %s\n%s" % [tr("ui.toxicity"), NumberFormat.format(state.toxicity), furnace])
	var stamp: String = str(state.inventory)
	if stamp == _stamp and not _buttons.is_empty():
		return
	_stamp = stamp
	for recipe_id: String in Game.content.recipes.keys():
		var recipe: Dictionary = Game.content.recipes.get(recipe_id, {})
		if not _buttons.has(recipe_id):
			var made: Button = InkTheme.button("")
			made.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			made.mouse_filter = Control.MOUSE_FILTER_PASS
			made.set_meta("base_font", 30)
			made.add_theme_font_size_override("font_size", Settings.font_size(30))
			made.pressed.connect(_brew.bind(recipe_id))
			_list.add_child(made)
			_buttons[recipe_id] = made
		var costs: PackedStringArray = PackedStringArray()
		var cost: Dictionary = recipe.get("cost", {})
		for item_id: String in cost.keys():
			(
				costs
				. append(
					(
						"%s %s/%s"
						% [
							JourneyText.item_name(item_id),
							NumberFormat.format(ItemBag.count(state, item_id)),
							NumberFormat.format(float(cost[item_id])),
						]
					)
				)
			)
		var ready_now: bool = AlchemyFlow.can_afford(state, recipe)
		var title: String = tr(str(recipe.get("name_key", recipe_id)))
		if ready_now:
			title = "● %s · %s" % [title, tr("ui.brew")]
		_buttons[recipe_id].text = "%s\n%s" % [title, " · ".join(costs)]
		_buttons[recipe_id].modulate.a = 1.0 if ready_now else 0.7


func _brew(recipe_id: String) -> void:
	var result: SimResult = Game.send(SimCommand.new("brew", {"recipe_id": recipe_id}))
	_error_key = "" if result.ok else result.error_key
	if result.ok:
		Audio.play_ui("furnace")
	refresh()


func _close() -> void:
	visible = false
	closed.emit()
