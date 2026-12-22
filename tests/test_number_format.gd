extends GutTest


func test_small_and_compact_values() -> void:
	assert_eq(NumberFormat.format(0.0), "0")
	assert_eq(NumberFormat.format(12.5), "12.5")
	assert_eq(NumberFormat.format(1230.0), "1.23K")
	assert_eq(NumberFormat.format(4500000.0), "4.5M")


func test_scientific_beyond_1e33() -> void:
	var text: String = NumberFormat.format(1.0e34)
	assert_true(text.contains("e"))


func test_chinese_units() -> void:
	assert_eq(NumberFormat.format(12000.0, true), "1.2万")
