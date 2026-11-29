extends GutTest

const RUN_SCENE := preload("res://scenes/main/run.tscn")

var _run: Run


func before_each() -> void:
	_run = add_child_autofree(RUN_SCENE.instantiate())
	_run.spawner.enabled = false


func after_each() -> void:
	get_tree().paused = false


## A test must never return with the tree paused (GUT's own timers would stop),
## so read the pause state and clear it in one go.
func _was_paused() -> bool:
	var paused := get_tree().paused
	get_tree().paused = false
	return paused


func test_player_death_shows_defeat() -> void:
	_run.player.health.take_damage(9999.0)
	assert_true(_run.ended)
	assert_true(_run.results_panel.visible)
	assert_eq(_run.results_panel.title_label.text, "RESULT_DEFEAT")
	assert_true(_was_paused())


func test_boss_death_shows_victory() -> void:
	_run.spawner.enabled = true
	_run.spawner.update(_run.config.map.boss_time, 0.016)
	assert_not_null(_run.boss)
	_run.boss.take_hit(1.0e9)
	assert_true(_run.ended)
	assert_eq(_run.results_panel.title_label.text, "RESULT_VICTORY")
	assert_true(_was_paused())


func test_run_ends_only_once() -> void:
	_run.end_run(true)
	_run.end_run(false)
	assert_eq(_run.results_panel.title_label.text, "RESULT_VICTORY")
	assert_true(_was_paused())


func test_results_show_time_kills_and_level() -> void:
	var previous := TranslationServer.get_locale()
	TranslationServer.set_locale("en")
	_run.elapsed = 65.0
	_run.kills = 12
	_run.end_run(false)
	assert_eq(_run.results_panel.stats_label.text, "Time: 01:05\nKills: 12\nLevel: 1")
	TranslationServer.set_locale(previous)
	assert_true(_was_paused())


func test_no_level_up_after_the_end() -> void:
	_run.end_run(false)
	_run._on_residue_collected(50)
	assert_false(_run.level_up_panel.visible)
	assert_true(_was_paused())
