extends GutTest

const RUN_SCENE := preload("res://scenes/main/run.tscn")


func test_run_sets_up_player_and_floor() -> void:
	var run: Run = add_child_autofree(RUN_SCENE.instantiate())
	assert_not_null(run.player.health)
	assert_eq(run.ground.color_a, run.config.map.ground_color_a)


func test_clock_follows_physics_time() -> void:
	var run: Run = add_child_autofree(RUN_SCENE.instantiate())
	# Called directly: GUT's simulate() would also tick idle pooled nodes.
	run._physics_process(0.5)
	run._physics_process(0.5)
	assert_almost_eq(run.elapsed, 1.0, 0.001)


func test_touching_enemy_hurts_player() -> void:
	var run: Run = add_child_autofree(RUN_SCENE.instantiate())
	run.spawner.enabled = false
	var data := EnemyData.new()
	data.max_hp = 1000000.0
	data.speed = 0.0
	data.contact_dps = 10.0
	var enemy := run.spawner.spawn(data, 1.0)
	enemy.global_position = run.player.global_position
	for i in 5:
		await get_tree().physics_frame
	assert_lt(run.player.health.current, run.player.health.maximum)


func test_invulnerable_player_takes_no_damage() -> void:
	var run: Run = add_child_autofree(RUN_SCENE.instantiate())
	run.spawner.enabled = false
	run.player.invulnerable = true
	var data := EnemyData.new()
	data.max_hp = 1000000.0
	data.speed = 0.0
	var enemy := run.spawner.spawn(data, 1.0)
	enemy.global_position = run.player.global_position
	for i in 5:
		await get_tree().physics_frame
	assert_eq(run.player.health.current, run.player.health.maximum)


func test_kills_are_counted() -> void:
	var run: Run = add_child_autofree(RUN_SCENE.instantiate())
	run.spawner.enabled = false
	var data := EnemyData.new()
	data.xp_value = 0
	run.spawner.spawn(data, 1.0).take_hit(999.0)
	assert_eq(run.kills, 1)
