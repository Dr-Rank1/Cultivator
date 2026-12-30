# gdlint: disable=max-public-methods
extends Node

## One call per feedback recipe. Honors Reduced Motion, haptics, and SFX volume.

signal beat(beat_name: String)

var shake_target: Control
var last_cue: String = ""
var _fx: FeelFx
var _toasts: ToastHost
var _voices: Array[AudioStreamPlayer] = []
var _voice: int = 0
var _cues: Dictionary = {}
var _streams: Dictionary = {}
var _last_tick: int = 0
var _stop_until: int = 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var audio: Dictionary = JSON.parse_string(
		FileAccess.get_file_as_string("res://data/audio.json")
	)
	_cues = audio.get("cues", {})
	for _i: int in int(audio.get("voices", 4)):
		var player: AudioStreamPlayer = AudioStreamPlayer.new()
		add_child(player)
		_voices.append(player)
	var layer: CanvasLayer = CanvasLayer.new()
	layer.layer = 50
	add_child(layer)
	_fx = FeelFx.new()
	layer.add_child(_fx)
	_toasts = ToastHost.new()
	layer.add_child(_toasts)


func calm() -> bool:
	return Settings.reduced_motion


func cue(cue_name: String) -> void:
	last_cue = cue_name
	if not _cues.has(cue_name):
		return
	var volume: float = Settings.master_volume * Settings.sfx_volume
	if volume <= 0.0 or DisplayServer.get_name() == "headless":
		return
	if not _streams.has(cue_name):
		_streams[cue_name] = load(str(_cues[cue_name]))
	_voice = (_voice + 1) % _voices.size()
	var player: AudioStreamPlayer = _voices[_voice]
	player.stream = _streams[cue_name]
	player.volume_db = linear_to_db(volume)
	player.play()


## Plays a haptic pattern: buzz, gap, buzz, ... in milliseconds.
func buzz(pattern: String) -> void:
	if Settings.haptics_off or not OS.has_feature("mobile"):
		return
	var steps: Array = Tokens.table("haptics").get(pattern, [])
	var at: float = 0.0
	for i: int in steps.size():
		var ms: int = int(steps[i])
		if i % 2 == 0:
			if at <= 0.0:
				Input.vibrate_handheld(ms)
			else:
				get_tree().create_timer(at, true, false, true).timeout.connect(
					Input.vibrate_handheld.bind(ms, -1.0)
				)
		at += float(ms) / 1000.0


func press(node: Control, down: bool = true) -> void:
	if calm():
		var fade: Tween = _tween(node)
		node.self_modulate.a = 0.7
		fade.tween_property(node, "self_modulate:a", 1.0, Tokens.t("fade"))
		return
	var tween: Tween = _tween(node)
	if down:
		var s: float = Tokens.t("press_scale")
		tween.tween_property(node, "offset_transform_scale", Vector2(s, s), Tokens.t("press"))
		tween.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	else:
		tween.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tween.tween_property(node, "offset_transform_scale", Vector2.ONE, Tokens.t("release"))


func hover_focus(node: Control, on: bool = true) -> void:
	if calm():
		return
	var s: float = Tokens.t("focus_scale") if on else 1.0
	_tween(node).tween_property(node, "offset_transform_scale", Vector2(s, s), Tokens.t("fade"))


func pop_in(node: Control, delay: float = 0.0) -> void:
	var tween: Tween = _tween(node)
	node.modulate.a = 0.0
	if calm():
		tween.tween_property(node, "modulate:a", 1.0, Tokens.t("fade"))
		return
	node.offset_transform_position = Vector2(0, Tokens.t("in_px"))
	tween.set_parallel().set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	tween.tween_property(node, "modulate:a", 1.0, Tokens.t("in")).set_delay(delay)
	tween.tween_property(node, "offset_transform_position", Vector2.ZERO, Tokens.t("in")).set_delay(
		delay
	)


func pop_out(node: Control, done: Callable = Callable()) -> void:
	var tween: Tween = _tween(node)
	var time: float = Tokens.t("fade") if calm() else Tokens.t("out")
	tween.set_parallel().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.tween_property(node, "modulate:a", 0.0, time)
	if not calm():
		tween.tween_property(node, "offset_transform_position", Vector2(0, Tokens.t("in_px")), time)
	if done.is_valid():
		tween.chain().tween_callback(done)


## Scale punch, used for arrivals and successes.
func punch(node: Control, from: float = 0.0, time: float = 0.0) -> void:
	var tween: Tween = _tween(node)
	if calm():
		node.self_modulate.a = 0.6
		tween.tween_property(node, "self_modulate:a", 1.0, Tokens.t("fade"))
		return
	var s: float = from if from > 0.0 else Tokens.t("pulse_scale")
	node.offset_transform_scale = Vector2(s, s)
	tween.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(
		node, "offset_transform_scale", Vector2.ONE, time if time > 0.0 else Tokens.t("in")
	)


func success(node: Control) -> void:
	cue("claim")
	buzz("claim")
	punch(node)
	_fx.burst(_center(node), Tokens.c("jade"), 16)


func deny(node: Control) -> void:
	cue("deny")
	buzz("deny")
	var tween: Tween = _tween(node)
	if calm():
		node.self_modulate.a = 0.5
		tween.tween_property(node, "self_modulate:a", 1.0, Tokens.t("fade"))
		return
	var step: float = Tokens.t("deny") / 7.0
	tween.set_trans(Tween.TRANS_SINE)
	for i: int in 6:
		var x: float = Tokens.t("deny_px") * (1.0 if i % 2 == 0 else -1.0)
		tween.tween_property(node, "offset_transform_position:x", x, step)
	tween.tween_property(node, "offset_transform_position:x", 0.0, step)


func claim(node: Control) -> void:
	cue("claim")
	buzz("claim")
	punch(node)
	_fx.burst(_center(node), Tokens.c("gold"), 20)


func reward_burst(at: Vector2, tier: String = "spirit", quiet: bool = false) -> void:
	if not quiet:
		cue("rare_" + tier)
		if Tokens.tier_rank(tier) >= 2:
			buzz("rare")
	_fx.burst(at, Tokens.tier_color(tier), int(Tokens.tier_value("rarity_burst", tier)))


## Counts a label up. `pattern` holds one %s for the number.
func count_up(label: Label, from: float, to: float, pattern: String = "%s") -> void:
	if label.has_meta("count"):
		(label.get_meta("count") as Tween).kill()
	if calm() or not label.is_inside_tree() or is_equal_approx(from, to):
		label.text = pattern % Kit.num(to)
		return
	var tween: Tween = label.create_tween().set_ignore_time_scale(true)
	label.set_meta("count", tween)
	var whole: bool = is_equal_approx(to, roundf(to)) or absf(to) >= 100.0
	tween.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.tween_method(
		func(v: float) -> void:
			label.text = pattern % Kit.num(roundf(v) if whole else v)
			var now: int = Time.get_ticks_msec()
			if now - _last_tick > int(Tokens.t("tick_every") * 1000.0):
				_last_tick = now
				cue("tick"),
		from,
		to,
		Tokens.t("count")
	)
	tween.tween_callback(func() -> void: label.text = pattern % Kit.num(to))


func fly_currency(from_node: Control, to_node: Control, icon: String, count: int = 6) -> void:
	if not is_instance_valid(from_node) or not is_instance_valid(to_node):
		return
	if calm():
		punch(to_node)
		return
	var target: WeakRef = weakref(to_node)
	_fx.fly(
		_center(from_node),
		_center(to_node),
		Kit.icon(icon),
		count,
		func() -> void:
			var node: Control = target.get_ref()
			if node != null:
				punch(node)
	)


func toast(text: String, kind: String = "info") -> void:
	_toasts.push(text, kind)


func clear_toasts() -> void:
	_toasts.clear()


func shake(strength: float = 12.0) -> void:
	if calm() or not is_instance_valid(shake_target) or not shake_target.is_inside_tree():
		return
	var tween: Tween = _tween(shake_target)
	var steps: int = 6
	for i: int in steps:
		var k: float = strength * (1.0 - float(i) / float(steps))
		var dir: Vector2 = Vector2.from_angle(float(i) * 2.4) * k
		tween.tween_property(
			shake_target, "offset_transform_position", dir, Tokens.t("shake") / float(steps)
		)
	tween.tween_property(shake_target, "offset_transform_position", Vector2.ZERO, 0.03)


func hit_stop(ms: int = 80) -> void:
	if calm():
		return
	Game.hit_stop_frames = maxi(Game.hit_stop_frames, int(ceil(float(ms) * 0.06)))
	_stop_until = Time.get_ticks_msec() + ms
	Engine.time_scale = 0.05


func _process(_delta: float) -> void:
	if _stop_until > 0 and Time.get_ticks_msec() >= _stop_until:
		_stop_until = 0
		Engine.time_scale = 1.0


func flash(color: Color) -> void:
	_fx.flash(color, calm())


func ceremony_beat(beat_name: String) -> float:
	beat.emit(beat_name)
	match beat_name:
		"anticipation":
			cue("sheet_open")
		"impact":
			cue("breakthrough_hit")
			buzz("breakthrough")
			hit_stop(int(Tokens.table("beats").get("hit_stop", 80)))
			flash(Tokens.c("text-light", 0.5))
			shake(16.0)
		"reveal":
			cue("level_up")
		"reward":
			cue("claim")
			buzz("claim")
	return float(Tokens.table("beats").get(beat_name, 0.3))


func burst(at: Vector2, color: Color, amount: int = 16) -> void:
	_fx.burst(at, color, amount)


func live_particles() -> int:
	return _fx.live()


## Endless soft pulse for a ready control. Returns the tween so callers can stop it.
func loop(node: CanvasItem, prop: String, low: Variant, high: Variant, time: float) -> Tween:
	node.set_indexed(prop, low)
	var tween: Tween = node.create_tween().set_loops()
	tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(node, prop, high, time * 0.5)
	tween.tween_property(node, prop, low, time * 0.5)
	return tween


func perfect() -> void:
	buzz("perfect")


func hit() -> void:
	buzz("hit")


func parry() -> void:
	buzz("parry")


func thunder() -> void:
	buzz("thunder")


func crescendo() -> void:
	buzz("crescendo")


func _tween(node: Control) -> Tween:
	node.offset_transform_enabled = true
	if node.has_meta("feel"):
		var old: Tween = node.get_meta("feel")
		if old.is_valid():
			old.kill()
			node.offset_transform_position = Vector2.ZERO
			node.modulate.a = 1.0
			node.self_modulate.a = 1.0
			if (
				node.offset_transform_scale
				!= Vector2(Tokens.t("press_scale"), Tokens.t("press_scale"))
			):
				node.offset_transform_scale = Vector2.ONE
	var tween: Tween = node.create_tween().set_ignore_time_scale(true)
	node.set_meta("feel", tween)
	return tween


func _center(node: Control) -> Vector2:
	return node.get_global_rect().get_center()
