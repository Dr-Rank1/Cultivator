extends GutTest


func test_back_closes_sheet_before_leaving_the_tab() -> void:
	var action: String = BackNav.decide({"settings": true, "tab": "adventure"})
	assert_eq(action, "close_settings")


func test_back_returns_to_cultivate_before_exit() -> void:
	assert_eq(BackNav.decide({"tab": "cave"}), "cultivate")
	assert_eq(BackNav.decide({"tab": "cultivate"}), "confirm_exit")


func test_back_holds_during_tribulation_and_dialogue() -> void:
	assert_eq(BackNav.decide({"tribulation": true, "tab": "cultivate"}), "hold")
	assert_eq(BackNav.decide({"balloon": true, "settings": true}), "hold")


func test_combat_back_pauses_then_closes_the_result() -> void:
	assert_eq(BackNav.decide({"combat": true, "combat_over": false}), "pause_combat")
	assert_eq(BackNav.decide({"combat": true, "combat_over": true}), "close_combat")
	assert_eq(BackNav.decide({"combat": true, "combat_pause": true}), "close_combat_pause")
