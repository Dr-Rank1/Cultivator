class_name CombatQuick
extends RefCounted

## Combat quick-use bar for heal pills.


static func build(host: Control, on_heal: Callable) -> Button:
	var button: Button = InkTheme.night_button(TranslationServer.translate("item.heal_pill"))
	button.pressed.connect(on_heal)
	host.add_child(button)
	return button


static func refresh(button: Button) -> void:
	if button == null or Game.sim == null:
		return
	var count: float = ItemBag.count(Game.sim.state, "heal_pill")
	button.text = (
		"%s %s" % [TranslationServer.translate("item.heal_pill"), NumberFormat.format(count)]
	)
	button.disabled = count < 1.0


static func use_heal() -> void:
	if Game.sim == null or Game.combat == null:
		return
	var preview: Dictionary = AlchemyFlow.preview_use(Game.sim.state, Game.content, "heal_pill")
	var result: SimResult = Game.send(SimCommand.new("use_pill", {"item_id": "heal_pill"}))
	if not result.ok:
		return
	Audio.play_ui("pill")
	var heal: float = Game.combat.state.player.max_hp * float(preview.get("predicted", 0.35))
	Game.combat.state.player.hp = minf(
		Game.combat.state.player.max_hp, Game.combat.state.player.hp + heal
	)
