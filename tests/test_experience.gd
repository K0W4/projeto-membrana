extends GutTest


func test_curve() -> void:
	assert_eq(Experience.xp_to_next(1), 5)
	assert_eq(Experience.xp_to_next(2), 15)
	assert_eq(Experience.xp_to_next(10), 95)


func test_add_below_threshold_keeps_level() -> void:
	var progress := Experience.new()
	assert_eq(progress.add(4), 0)
	assert_eq(progress.level, 1)
	assert_eq(progress.xp, 4)


func test_add_carries_over_multiple_levels() -> void:
	var progress := Experience.new()
	assert_eq(progress.add(5), 1)
	assert_eq(progress.level, 2)
	assert_eq(progress.xp, 0)
	# Level 2 needs 15, level 3 needs 25: 40 XP is exactly two levels.
	assert_eq(progress.add(40), 2)
	assert_eq(progress.level, 4)
	assert_eq(progress.xp, 0)
