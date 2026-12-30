extends GutTest

var db: ContentDB


func before_all() -> void:
	db = ContentDB.new()
	db.load_from_dir()


func _use(state: GameState, item_id: String) -> SimResult:
	ItemBag.add(state, db, item_id, 1.0)
	return ItemFlow.handle(
		state, db, SimRng.new(1), SimCommand.new("use_pill", {"item_id": item_id})
	)


func _duel() -> CombatSim:
	var combat: CombatSim = CombatSim.new(SimRng.new(1), db)
	combat.start("dew_hare", Loadout.starters(db), "body_tempering")
	return combat


func test_incense_buff_applies_and_expires() -> void:
	var state: GameState = GameState.new()
	var before: float = ItemMods.from_state(state, db).total("atk", 10.0)
	assert_true(_use(state, "peak_incense").ok)
	assert_almost_eq(ItemMods.from_state(state, db).total("atk", 10.0), before * 1.1, 0.001)
	assert_gt(Consumables.remaining(state, db, "peak_incense"), 0.0)
	AlchemyFlow.tick(state, db, 601.0)
	assert_almost_eq(ItemMods.from_state(state, db).total("atk", 10.0), before, 0.001)


func test_cleanse_and_seek() -> void:
	var state: GameState = GameState.new()
	state.toxicity = 30.0
	assert_true(_use(state, "jade_incense").ok)
	assert_eq(state.toxicity, 10.0)
	assert_true(_use(state, "seek_talisman").ok)
	assert_eq(Consumables.take_seek(state), 1)
	assert_eq(Consumables.remaining(state, db, "seek_talisman"), 4.0)


func test_unusable_items_are_refused() -> void:
	var state: GameState = GameState.new()
	assert_eq(_use(state, "talisman").error_key, "error.not_usable")
	assert_false(Consumables.usable(db, "foundation_pill"))
	assert_true(Consumables.usable(db, "qi_pill"))


func test_combat_quick_items() -> void:
	var state: GameState = GameState.new()
	var combat: CombatSim = _duel()
	var rng: SimRng = SimRng.new(1)
	assert_eq(Consumables.quick_item(state, db), "")
	ItemBag.add(state, db, "guard_talisman", 1.0)
	ItemBag.add(state, db, "swift_talisman", 1.0)
	ItemBag.add(state, db, "heal_pill", 1.0)
	assert_eq(Consumables.quick_item(state, db), "heal_pill")
	var player: CombatActor = combat.state.player
	player.hp = 1.0
	assert_true(Consumables.use_in_combat(state, db, rng, combat, "heal_pill").ok)
	assert_gt(player.hp, 1.0)
	assert_true(Consumables.use_in_combat(state, db, rng, combat, "guard_talisman").ok)
	assert_gt(player.shield, 0.0)
	player.cooldowns["basic_strike"] = 10
	assert_true(Consumables.use_in_combat(state, db, rng, combat, "swift_talisman").ok)
	assert_true(player.cooldowns.is_empty())
	assert_false(Consumables.use_in_combat(state, db, rng, combat, "swift_talisman").ok)


func test_brew_quality_changes_effect() -> void:
	var state: GameState = GameState.new()
	state.alchemy_unlocked = true
	state.alchemy_skill = 3.0
	state.bag_capacity = 1
	var recipe: Dictionary = db.recipes["qi_pill"]
	for item_id: String in recipe["cost"]:
		LootRoll.grant(state, item_id, float(recipe["cost"][item_id]))
	LootRoll.grant(state, "iron_ore", 1.0)
	assert_true(AlchemyFlow.can_afford(state, recipe))
	assert_true(AlchemyFlow.start_brew(state, db, "qi_pill").ok)
	AlchemyFlow.tick(state, db, 100.0)
	assert_eq(ItemBag.count(state, "qi_pill"), 1.0)
	var preview: Dictionary = AlchemyFlow.preview_use(state, db, "qi_pill")
	assert_almost_eq(float(preview["predicted"]), 0.25 * 1.3, 0.001)


func test_selling_a_stack_pays_stones() -> void:
	var state: GameState = GameState.new()
	ItemBag.add(state, db, "star_sand", 2.0)
	var result: SimResult = Consumables.sell(state, db, "star_sand")
	assert_true(result.ok)
	assert_eq(state.stones, 120.0)
	assert_eq(ItemBag.count(state, "star_sand"), 0.0)
	assert_false(Consumables.sell(state, db, "star_sand").ok)


func test_tribulation_spends_from_the_bag() -> void:
	var state: GameState = GameState.new()
	state.realm_id = "qi_condensation"
	ItemBag.add(state, db, "foundation_pill", 1.0)
	ItemBag.add(state, db, "ward_talisman", 1.0)
	assert_eq(state.talismans, 1)
	TribulationPrep.spend(state, db, {"use_pill": true, "use_talisman": true})
	ItemBag.sync_legacy(state)
	assert_eq(state.foundation_pills, 0)
	assert_eq(state.talismans, 0)


func test_upgrade_strengthens_and_refine_finds_free_slot() -> void:
	var state: GameState = GameState.new()
	var uid: String = ArtifactFlow.grant(state, db, "iron_saber", SimRng.new(1))
	ArtifactFlow.equip(state, db, uid)
	var before: float = ItemMods.from_state(state, db).total("atk", 0.0)
	state.stones = 100.0
	ItemBag.add(state, db, "spirit_ore", 1.0)
	assert_true(ArtifactFlow.upgrade(state, db, uid).ok)
	assert_almost_eq(ItemMods.from_state(state, db).total("atk", 0.0), before * 1.2, 0.001)
	ItemBag.add(state, db, "refine_stone", 2.0)
	for i: int in 2:
		assert_eq(ArtifactFlow.free_inlay(ArtifactFlow.find(state, uid), "wood"), i)
		assert_true(ArtifactFlow.refine(state, db, uid, i, "wood").ok)
	assert_eq(ArtifactFlow.free_inlay(ArtifactFlow.find(state, uid), "wood"), -1)
