class_name MetaFlow
extends RefCounted

## Meta commands: Dao Tree, reincarnation, mandates, tutorial, hints.


static func owns(kind: String) -> bool:
	if Honors.owns(kind):
		return true
	return (
		[
			"dao_buy",
			"dao_respec",
			"reincarnate",
			"mandate_refresh",
			"mandate_claim",
			"mandate_note",
			"tutorial_advance",
			"tutorial_skip",
			"hint_take",
		]
		. has(kind)
	)


static func handle(
	state: GameState,
	content: ContentDB,
	rng: SimRng,
	clock: SimClock,
	events: EventLog,
	command: SimCommand
) -> SimResult:
	var result: SimResult = SimResult.fail("error.unknown_command")
	if Honors.owns(command.kind):
		return Honors.handle(state, content, command)
	match command.kind:
		"dao_buy":
			result = DaoTree.buy(state, content, str(command.payload.get("node_id", "")))
		"dao_respec":
			result = DaoTree.respec(state, content)
		"reincarnate":
			result = _reincarnate(state, content, rng, clock, events)
		"mandate_refresh":
			Mandates.refresh(
				state,
				content,
				clock.unix_seconds(),
				int(command.payload.get("tz", state.mandate_tz))
			)
			result = SimResult.success()
		"mandate_claim":
			result = Mandates.claim(state, content, str(command.payload.get("mandate_id", "")))
		"mandate_note":
			track(
				state,
				content,
				str(command.payload.get("kind", "")),
				float(command.payload.get("amount", 1.0))
			)
			result = SimResult.success()
		"tutorial_advance":
			TutorialFlow.advance(state, content, str(command.payload.get("step_id", "")))
			result = SimResult.success()
		"tutorial_skip":
			TutorialFlow.skip(state)
			result = SimResult.success()
		"hint_take":
			var key: String = TutorialFlow.hint(
				state, content, str(command.payload.get("hint_id", ""))
			)
			result = SimResult.success_data({"text_key": key})
	return result


static func track(state: GameState, content: ContentDB, kind: String, amount: float = 1.0) -> void:
	if kind == "":
		return
	Mandates.note(state, kind, amount)
	TutorialFlow.advance(state, content, kind)


static func _reincarnate(
	_state: GameState, _content: ContentDB, _rng: SimRng, _clock: SimClock, _events: EventLog
) -> SimResult:
	return SimResult.fail("error.use_sim")
