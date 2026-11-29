extends GutTest

const RUN_SCENE := preload("res://scenes/main/run.tscn")


func test_format_time() -> void:
	assert_eq(Hud.format_time(0.0), "00:00")
	assert_eq(Hud.format_time(65.9), "01:05")
	assert_eq(Hud.format_time(1200.0), "20:00")


func test_bars_follow_player_state() -> void:
	var run: Run = add_child_autofree(RUN_SCENE.instantiate())
	run.spawner.enabled = false
	run.player.health.take_damage(25.0)
	run.player.sanity.current = 40.0
	run.hud._process(0.0)
	assert_eq(run.hud.get_node("HpBar").value, 75.0)
	assert_eq(run.hud.get_node("SanBar").value, 40.0)
	assert_eq(run.hud.get_node("XpBar").max_value, float(Experience.xp_to_next(1)))


func test_boss_bar_shows_only_with_boss() -> void:
	var run: Run = add_child_autofree(RUN_SCENE.instantiate())
	run.spawner.enabled = false
	run.hud._process(0.0)
	assert_false(run.hud.get_node("BossBar").visible)
	run.boss = run.spawner.spawn(run.config.map.boss, 1.0)
	run.hud._process(0.0)
	assert_true(run.hud.get_node("BossBar").visible)
	assert_eq(run.hud.get_node("BossBar").value, run.boss.hp)
