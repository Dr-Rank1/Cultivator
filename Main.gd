extends Control

## Boot screen: version, ticking clock, save recovery message.

@onready var _title: Label = $Center/VBox/TitleLabel
@onready var _version: Label = $Center/VBox/VersionLabel
@onready var _clock: Label = $Center/VBox/ClockLabel
@onready var _qi: Label = $Center/VBox/QiLabel
@onready var _status: Label = $Center/VBox/StatusLabel


func _ready() -> void:
	EventBus.save_message.connect(_on_save_message)
	_title.text = tr("ui.title")
	if Game.sim != null and Game.sim.state.recovery_key != "":
		_status.text = tr(Game.sim.state.recovery_key)
	elif Game.did_load_save:
		_status.text = tr("ui.save_loaded")
	else:
		_status.text = tr("ui.save_new")
	_refresh()


func _process(_delta: float) -> void:
	_refresh()


func _refresh() -> void:
	if Game.sim == null:
		return
	var state: GameState = Game.sim.state
	_version.text = "%s %s" % [tr("ui.version"), Game.version_text]
	_clock.text = "%s %s" % [tr("ui.clock"), NumberFormat.format(state.game_seconds)]
	_qi.text = "%s %s" % [tr("ui.qi"), NumberFormat.format(state.qi)]
	if _status.text.is_empty():
		_status.text = tr("ui.save_loaded")


func _on_save_message(message_key: String) -> void:
	_status.text = tr(message_key)
