extends GutTest


func test_stress_scene_keeps_300_enemies_around_an_invulnerable_player() -> void:
	var stress: Node = add_child_autofree(load("res://scenes/main/stress_test.tscn").instantiate())
	for i in 2:  # process_frame fires before _process, so wait two
		await get_tree().process_frame
	assert_eq(stress.run.enemy_pool.active.size(), 300)
	assert_true(stress.run.player.invulnerable)
	assert_false(stress.run.spawner.enabled)
	assert_gt(stress.run.weapon_nodes.size(), 1, "every base weapon is equipped")
