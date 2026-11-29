extends GutTest


func _weapon() -> WeaponData:
	var w := WeaponData.new()
	w.damage = 10.0
	w.damage_per_level = 5.0
	w.cooldown = 1.0
	w.cooldown_per_level = 0.4
	w.amount = 1
	w.amount_per_level = 0.5
	w.area = 20.0
	w.area_per_level = 4.0
	return w


func test_weapon_stats_scale_with_level() -> void:
	var w := _weapon()
	assert_eq(w.damage_at(1), 10.0)
	assert_eq(w.damage_at(3), 20.0)
	assert_eq(w.area_at(2), 24.0)
	assert_almost_eq(w.cooldown_at(2), 0.6, 0.001)


func test_cooldown_never_goes_below_minimum() -> void:
	assert_eq(_weapon().cooldown_at(5), WeaponData.MIN_COOLDOWN)


func test_fractional_amount_rounds_down() -> void:
	var w := _weapon()
	assert_eq(w.amount_at(1), 1)
	assert_eq(w.amount_at(2), 1)
	assert_eq(w.amount_at(3), 2)


func test_is_evolution() -> void:
	var evolved := WeaponData.new()
	assert_false(evolved.is_evolution())
	evolved.evolves_from.append(_weapon())
	assert_true(evolved.is_evolution())


func test_phase_at_picks_latest_started_phase() -> void:
	var map := MapData.new()
	var early := SpawnPhase.new()
	early.start_time = 10.0
	var late := SpawnPhase.new()
	late.start_time = 60.0
	map.phases.append(early)
	map.phases.append(late)
	assert_null(map.phase_at(5.0))
	assert_eq(map.phase_at(10.0), early)
	assert_eq(map.phase_at(59.9), early)
	assert_eq(map.phase_at(60.0), late)
	assert_eq(map.phase_at(9999.0), late)


func test_run_config_defaults() -> void:
	var config := RunConfig.new()
	assert_eq(config.base_max_hp, 100.0)
	assert_eq(config.base_max_san, 100.0)
	assert_eq(config.base_san_regen, 2.0)
	assert_eq(config.base_move_speed, 90.0)
	assert_eq(config.base_pickup_radius, 32.0)
