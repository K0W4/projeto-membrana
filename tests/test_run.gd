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
