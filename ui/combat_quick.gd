class_name CombatQuick
extends RefCounted

## Combat quick-use button and the grid of up to eight techniques.

const SLOTS: int = 8


static func refresh(button: Button) -> void:
	if button == null or Game.sim == null:
		return
	var item_id: String = Consumables.quick_item(Game.sim.state, Game.content)
	var shown: String = item_id if item_id != "" else "heal_pill"
	var count: float = ItemBag.count(Game.sim.state, shown)
	button.text = "%s %s" % [JourneyText.item_name(shown), NumberFormat.format(count)]
	button.disabled = item_id == ""


static func use_heal() -> void:
	if Game.sim == null or Game.combat == null:
		return
	var item_id: String = Consumables.quick_item(Game.sim.state, Game.content)
	if Game.sim.use_in_combat(Game.combat, item_id).ok:
		Audio.play_ui("pill")


static func build_grid(column: Control) -> GridContainer:
	var grid: GridContainer = GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 8)
	column.add_child(grid)
	for i: int in SLOTS:
		var button: Button = InkTheme.night_button("")
		button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		button.pressed.connect(_cast.bind(i))
		grid.add_child(button)
		InkTheme.cooldown_sweep(button)
	return grid


static func refresh_grid(grid: GridContainer, state: CombatState) -> void:
	var loadout: Array[String] = state.player.loadout
	var dense: bool = loadout.size() > 4
	for i: int in SLOTS:
		var button: Button = grid.get_child(i)
		button.visible = i < loadout.size()
		if not button.visible:
			continue
		var tech_id: String = loadout[i]
		var tech: Dictionary = Game.content.techniques.get(tech_id, {})
		var cd: int = int(state.player.cooldowns.get(tech_id, 0))
		var cost: float = float(tech.get("qi_cost", 0.0))
		var info: String = "%s %s" % [JourneyText.t("ui.qi"), NumberFormat.format(cost)]
		if cd > 0:
			info += "  %s %s" % [JourneyText.t("ui.cd"), NumberFormat.format(float(cd))]
		button.text = "%s\n%s" % [JourneyText.technique_title(tech_id), info]
		var size: int = 28 if dense else 36
		if int(button.get_meta("base_font", 36)) != size:
			button.set_meta("base_font", size)
			button.add_theme_font_size_override("font_size", Settings.font_size(size))
		button.disabled = cd > 0 or state.player.qi < cost
		var sweep: ProgressBar = button.get_child(0)
		sweep.visible = cd > 0
		sweep.value = float(cd) / maxf(float(tech.get("cooldown_ticks", 1)), 1.0)


static func _cast(index: int) -> void:
	if Game.combat == null or index >= Game.combat.state.player.loadout.size():
		return
	Game.send_combat("cast", {"technique_id": Game.combat.state.player.loadout[index]})
