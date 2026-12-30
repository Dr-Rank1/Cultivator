class_name ToastHost
extends VBoxContainer

## Queue of short notices. At most two show at once.

const ICONS: Dictionary = {
	"info": "info", "error": "injury", "good": "check", "loot": "treasure", "goal": "goal"
}
const TONES: Dictionary = {
	"info": "azure-text", "error": "cinnabar-text", "good": "jade", "loot": "gold", "goal": "gold"
}

var _queue: Array[Array] = []
var _shown: Array[String] = []


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	offset_left = 64
	offset_right = -64
	offset_top = 300
	add_theme_constant_override("separation", 8)


func push(text: String, kind: String = "info") -> void:
	if text == "" or _shown.has(text):
		return
	for waiting: Array in _queue:
		if waiting[0] == text:
			return
	_queue.append([text, kind])
	if _queue.size() > 4:
		_queue.pop_front()
	_pump()


func clear() -> void:
	_queue.clear()
	_shown.clear()
	Kit.clear(self)


func _pump() -> void:
	while not _queue.is_empty() and _shown.size() < int(Tokens.t("toast_max")):
		var next: Array = _queue.pop_front()
		_show(next[0], next[1])


func _show(text: String, kind: String) -> void:
	_shown.append(text)
	var tone: Color = Tokens.c(TONES.get(kind, "azure-text"))
	var card: PanelContainer = Kit.panel(
		"ToastError" if kind == "error" else "ToastCard",
		Kit.row([Kit.glyph(ICONS.get(kind, "info"), 44, tone), Kit.label(text)])
	)
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.custom_minimum_size.y = 88
	add_child(card)
	Feel.pop_in(card)
	var tween: Tween = card.create_tween().set_ignore_time_scale(true)
	tween.tween_interval(Tokens.t("toast_hold"))
	tween.tween_property(card, "modulate:a", 0.0, Tokens.t("toast"))
	tween.tween_callback(
		func() -> void:
			_shown.erase(text)
			card.queue_free()
			_pump()
	)
