extends GutTest


func test_pseudolocale_lengthens_and_accents_every_string() -> void:
	var catalog: I18nCatalog = I18nCatalog.new()
	catalog.load_csv()
	assert_eq(catalog.load_error, "")
	assert_gt(catalog.keys.size(), 100)
	for key: String in catalog.keys.keys():
		var source: String = str(catalog.keys[key])
		if source == "":
			continue
		var pseudo: String = _pseudo(source)
		assert_gt(pseudo.length(), source.length(), key)
		assert_ne(pseudo, source, key)


func _pseudo(source: String) -> String:
	var accents: Dictionary = {
		"a": "á",
		"e": "é",
		"i": "í",
		"o": "ó",
		"u": "ú",
		"A": "Á",
		"E": "É",
		"I": "Í",
		"O": "Ó",
		"U": "Ú",
	}
	var out: String = "["
	for i: int in source.length():
		var ch: String = source.substr(i, 1)
		out += str(accents.get(ch, ch))
	var pad: int = maxi(int(ceil(float(source.length()) * 0.3)), 1)
	for _n: int in pad:
		out += "·"
	return out + "]"
