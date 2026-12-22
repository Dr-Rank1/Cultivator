class_name ItemFlow
extends RefCounted

## Command facade for bag, alchemy, and artifacts.


static func handle(
	state: GameState, content: ContentDB, rng: SimRng, command: SimCommand
) -> SimResult:
	var result: SimResult = SimResult.fail("error.unknown_command")
	match command.kind:
		"unlock_alchemy":
			state.alchemy_unlocked = true
			result = SimResult.success()
		"brew":
			result = AlchemyFlow.start_brew(
				state, content, str(command.payload.get("recipe_id", ""))
			)
		"use_pill":
			result = AlchemyFlow.use_pill(
				state, content, rng, str(command.payload.get("item_id", ""))
			)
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
		"grant_artifact":
			result = _grant_artifact(state, content, rng, str(command.payload.get("def_id", "")))
	return result


static func owns(kind: String) -> bool:
	return (
		[
			"unlock_alchemy",
			"brew",
			"use_pill",
			"equip_artifact",
			"unequip_artifact",
			"refine_artifact",
			"dismantle_artifact",
			"upgrade_artifact",
			"upgrade_bag",
			"grant_artifact",
		]
		. has(kind)
	)


static func _grant_artifact(
	state: GameState, content: ContentDB, rng: SimRng, def_id: String
) -> SimResult:
	var uid: String = ArtifactFlow.grant(state, content, def_id, rng)
	if uid == "":
		return SimResult.fail("ui.bag_full")
	return SimResult.success_data({"uid": uid})


static func _upgrade_bag(state: GameState, content: ContentDB) -> SimResult:
	var cost: float = content.item_float("bag_upgrade_stones", 40.0)
	if state.stones < cost:
		return SimResult.fail("ui.need_stones")
	state.stones -= cost
	state.bag_capacity += int(content.item_float("bag_upgrade_slots", 8.0))
	return SimResult.success_data({"capacity": state.bag_capacity})
