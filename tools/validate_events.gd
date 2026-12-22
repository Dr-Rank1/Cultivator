extends SceneTree

## Headless event graph validator. Exit 1 if any .dialogue file fails.


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var catalog: I18nCatalog = I18nCatalog.new()
	catalog.load_csv()
	var db: ContentDB = ContentDB.new()
	db.load_from_dir()
	var errors: Array[String] = []
	errors.append_array(db.load_errors)
	for event_id: String in db.event_order:
		var event: Dictionary = db.events[event_id]
		var path: String = str(event.get("file", ""))
		errors.append_array(EventGraph.validate_file(path, catalog.keys))
	if errors.is_empty():
		print("validate_events clean")
		quit(0)
		return
	for error: String in errors:
		printerr(error)
	quit(1)
