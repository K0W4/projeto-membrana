extends GutTest


func test_spend_when_enough() -> void:
	var san := Sanity.new(100.0, 2.0)
	assert_true(san.try_spend(30.0))
	assert_eq(san.current, 70.0)


func test_refuses_when_not_enough_and_keeps_value() -> void:
	var san := Sanity.new(100.0, 2.0)
	san.try_spend(30.0)
	assert_false(san.try_spend(80.0))
	assert_eq(san.current, 70.0)


func test_regenerates_over_time() -> void:
	var san := Sanity.new(100.0, 2.0)
	san.try_spend(30.0)
	san.tick(1.0)
	assert_almost_eq(san.current, 72.0, 0.001)


func test_regeneration_stops_at_maximum() -> void:
	var san := Sanity.new(100.0, 2.0)
	san.try_spend(1.0)
	san.tick(10.0)
	assert_eq(san.current, 100.0)
