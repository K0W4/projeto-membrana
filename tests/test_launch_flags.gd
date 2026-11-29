extends GutTest


func test_parse_query() -> void:
	assert_eq(LaunchFlags.parse("?stress&speed=4"), {"stress": "", "speed": "4"})
	assert_eq(LaunchFlags.parse("fps"), {"fps": ""})
	assert_eq(LaunchFlags.parse(""), {})
	assert_eq(LaunchFlags.parse("?"), {})


func test_no_flags_when_run_by_the_test_runner() -> void:
	assert_eq(LaunchFlags.current(), {})
