extends GutTest


func after_each() -> void:
	LaunchFlags.apply_speed(1.0)


func test_parse_query() -> void:
	assert_eq(LaunchFlags.parse("?stress&speed=4"), {"stress": "", "speed": "4"})
	assert_eq(LaunchFlags.parse("fps"), {"fps": ""})
	assert_eq(LaunchFlags.parse(""), {})
	assert_eq(LaunchFlags.parse("?"), {})


func test_no_flags_when_run_by_the_test_runner() -> void:
	assert_eq(LaunchFlags.current(), {})


func test_speed_scales_time_and_physics_ticks() -> void:
	LaunchFlags.apply_speed(4.0)
	assert_eq(Engine.time_scale, 4.0)
	assert_eq(Engine.physics_ticks_per_second, 240)
	assert_eq(Engine.max_physics_steps_per_frame, 32)


func test_bad_speed_falls_back_to_normal() -> void:
	LaunchFlags.apply_speed(0.0)
	assert_eq(Engine.time_scale, 1.0)
	assert_eq(Engine.physics_ticks_per_second, 60)
