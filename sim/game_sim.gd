class_name GameSim
extends RefCounted

## Pure simulation facade. Inject Rng, Clock, and ContentDB.

const OFFLINE_CHUNK_SECONDS: float = 30.0
const OFFLINE_CHUNK_AFTER: float = 600.0

var state: GameState = GameState.new()
var events: EventLog = EventLog.new()
var pipeline: TickPipeline = TickPipeline.new()

var _rng: SimRng
var _clock: SimClock
var _content: ContentDB
var _qi_per_second: float = 1.0
var _offline_cap_seconds: float = 28800.0


func _init(rng: SimRng, clock: SimClock, content: ContentDB) -> void:
	_rng = rng
	_clock = clock
	_content = content
	_qi_per_second = content.tuning_float("qi_base_per_second", 1.0)
	_offline_cap_seconds = content.tuning_float("offline_cap_seconds", 28800.0)
	state.seed = rng.seed_value()
	state.rng_state = rng.get_state()
	state.last_unix = clock.unix_seconds()


func apply_command(command: SimCommand) -> SimResult:
	match command.kind:
		"noop":
			return SimResult.success()
		_:
			return SimResult.fail("error.unknown_command")


func process_frame(frame_dt: float) -> void:
	var ticks: int = pipeline.consume(frame_dt)
	for _i: int in ticks:
		_tick_once(pipeline.tick_dt())


func advance(seconds: float) -> void:
	if seconds <= 0.0:
		return
	if seconds > OFFLINE_CHUNK_AFTER:
		var remaining: float = seconds
		while remaining > 0.0:
			var chunk: float = minf(OFFLINE_CHUNK_SECONDS, remaining)
			_apply_seconds(chunk)
			remaining -= chunk
		return
	_apply_seconds(seconds)


func apply_offline() -> float:
	var now: float = _clock.unix_seconds()
	var elapsed: float = now - state.last_unix
	if elapsed < 0.0:
		elapsed = 0.0
	if elapsed > _offline_cap_seconds:
		elapsed = _offline_cap_seconds
	advance(elapsed)
	state.last_unix = now
	if elapsed > 0.0:
		events.push(SimEvent.new("offline_applied", {"seconds": elapsed}))
	return elapsed


func snapshot() -> GameState:
	state.rng_state = _rng.get_state()
	return state


func load_state(loaded: GameState) -> void:
	state = loaded
	_rng = SimRng.new(state.seed)
	if state.rng_state != 0:
		_rng.set_state(state.rng_state)


func _tick_once(dt: float) -> void:
	state.tick += 1
	_apply_seconds(dt)
	events.push(SimEvent.new("tick", {"tick": state.tick, "qi": state.qi}))


func _apply_seconds(seconds: float) -> void:
	state.game_seconds += seconds
	state.qi += _qi_per_second * seconds
	state.last_unix = _clock.unix_seconds()
