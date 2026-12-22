extends GutTest


func test_every_event_graph_validates() -> void:
	var catalog: I18nCatalog = I18nCatalog.new()
	catalog.load_csv()
	var db: ContentDB = ContentDB.new()
	db.load_from_dir()
	assert_eq(db.load_errors.size(), 0, str(db.load_errors))
	assert_gte(db.event_order.size(), 12)
	var errors: Array[String] = []
	for event_id: String in db.event_order:
		var event: Dictionary = db.events[event_id]
		errors.append_array(EventGraph.validate_file(str(event.get("file", "")), catalog.keys))
	assert_eq(errors.size(), 0, str(errors))


func test_whitelist_rejects_arbitrary_calls() -> void:
	var catalog: I18nCatalog = I18nCatalog.new()
	catalog.load_csv()
	var bad: String = "~ start\nnarrator: Hi [ID:event.mei_herbs.1]\n$> Game.save()\n=> END\n"
	var errors: Array[String] = EventGraph.validate_text(bad, "bad", catalog.keys)
	assert_gt(errors.size(), 0)


func test_choice_must_lead_somewhere() -> void:
	var catalog: I18nCatalog = I18nCatalog.new()
	catalog.load_csv()
	var bad: String = "~ start\n- Alone [ID:event.mei_herbs.choice_ask]\n=> END\n"
	var errors: Array[String] = EventGraph.validate_text(bad, "bad", catalog.keys)
	assert_gt(errors.size(), 0)
