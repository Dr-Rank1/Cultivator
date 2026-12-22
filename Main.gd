extends Control

var _count: int = 0

@onready var _label: Label = $Center/VBox/CountLabel
@onready var _button: Button = $Center/VBox/IncrementButton


func _ready() -> void:
	_refresh()
	_button.pressed.connect(_on_increment_pressed)


func _on_increment_pressed() -> void:
	_count += 1
	_refresh()


func _refresh() -> void:
	_label.text = "Count: %d" % _count
