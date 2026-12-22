extends VBoxContainer

## Placeholder for tabs that are not built yet.

var _title: Label


func _ready() -> void:
	alignment = BoxContainer.ALIGNMENT_CENTER
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_theme_constant_override("separation", 20)
	_title = InkTheme.label("", 52, InkTheme.INK, true)
	add_child(_title)
	add_child(InkTheme.label(tr("ui.sealed"), 40, InkTheme.CINNABAR, true))
	add_child(InkTheme.label(tr("ui.sealed_body"), 32, InkTheme.INK_SOFT))


func show_tab(title_key: String) -> void:
	if _title != null:
		_title.text = tr(title_key)
