extends GutTest


func test_starts_full() -> void:
	var health := Health.new(100.0)
	assert_eq(health.current, 100.0)
	assert_false(health.is_dead())


func test_take_damage_reduces_and_clamps_at_zero() -> void:
	var health := Health.new(100.0)
	health.take_damage(30.0)
	assert_eq(health.current, 70.0)
	health.take_damage(500.0)
	assert_eq(health.current, 0.0)
	assert_true(health.is_dead())


func test_died_is_emitted_once() -> void:
	var health := Health.new(10.0)
	watch_signals(health)
	health.take_damage(10.0)
	health.take_damage(10.0)
	assert_signal_emit_count(health, "died", 1)


func test_raising_maximum_heals_by_the_gain() -> void:
	var health := Health.new(100.0)
	health.take_damage(50.0)
	health.set_maximum(120.0)
	assert_eq(health.maximum, 120.0)
	assert_eq(health.current, 70.0)


func test_lowering_maximum_clamps_current() -> void:
	var health := Health.new(100.0)
	health.set_maximum(60.0)
	assert_eq(health.current, 60.0)
