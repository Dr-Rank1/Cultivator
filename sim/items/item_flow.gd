class_name ItemFlow
extends RefCounted

## Command facade for bag, alchemy, and artifacts.


static func handle(
	state: GameState, content: ContentDB, rng: SimRng, command: SimCommand
) -> SimResult:
	var result: SimResult = SimResult.fail("error.unknown_command")
	match command.kind:
		"brew":
			result = AlchemyFlow.start_brew(
				state, content, str(command.payload.get("recipe_id", ""))
			)
		"use_pill":
			var item_id: String = str(command.payload.get("item_id", ""))
			var item: Dictionary = content.items.get(item_id, {})
			if str(item.get("kind", "pill")) == "pill":
				result = AlchemyFlow.use_pill(state, content, rng, item_id)
			else:
				result = Consumables.use(state, content, item_id)
		"sell_item":
			result = Consumables.sell(state, content, str(command.payload.get("item_id", "")))
		"toggle_technique":
			result = Loadout.toggle(state, content, str(command.payload.get("technique_id", "")))
		"auto_loadout":
			result = Loadout.reset(state)
		"set_puppet":
			result = SpiritPuppet.configure(state, content, command.payload)
		"equip_artifact":
			result = ArtifactFlow.equip(state, content, str(command.payload.get("uid", "")))
		"unequip_artifact":
			result = ArtifactFlow.unequip(state, str(command.payload.get("slot", "")))
		"refine_artifact":
			result = ArtifactFlow.refine(
				state,
				content,
				str(command.payload.get("uid", "")),
				int(command.payload.get("index", 0)),
				str(command.payload.get("element", "wood"))
			)
		"dismantle_artifact":
			result = ArtifactFlow.dismantle(state, content, str(command.payload.get("uid", "")))
		"upgrade_artifact":
			result = ArtifactFlow.upgrade(state, content, str(command.payload.get("uid", "")))
		"upgrade_bag":
			result = _upgrade_bag(state, content)
	return result


static func owns(kind: String) -> bool:
	return (
		[
			"brew",
			"use_pill",
			"equip_artifact",
			"unequip_artifact",
			"refine_artifact",
			"dismantle_artifact",
			"upgrade_artifact",
			"upgrade_bag",
			"sell_item",
			"toggle_technique",
			"auto_loadout",
			"set_puppet",
		]
		. has(kind)
	)


static func _upgrade_bag(state: GameState, content: ContentDB) -> SimResult:
	var cost: float = content.item_float("bag_upgrade_stones", 40.0)
	if state.stones < cost:
		return SimResult.fail("ui.need_stones")
	state.stones -= cost
	state.bag_capacity += int(content.item_float("bag_upgrade_slots", 8.0))
	return SimResult.success_data({"capacity": state.bag_capacity})
