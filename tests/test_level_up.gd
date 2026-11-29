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


func _drop(offset: Vector2, value: int) -> Residue:
	var residue := _run.residue_pool.acquire() as Residue
	residue.drop(_run.player.global_position + offset, value, _run.player, _run.residue_pool)
	return residue


func _physics_frames(count: int) -> void:
	for i in count:
		await get_tree().physics_frame


func test_killed_enemy_drops_residue() -> void:
	var data := EnemyData.new()
	data.xp_value = 2
	var enemy := _run.spawner.spawn(data, 1.0)
	enemy.take_hit(999.0)
	assert_eq(_run.residue_pool.active.size(), 1)
	assert_eq((_run.residue_pool.active[0] as Residue).value, 2)


func test_residue_in_range_is_pulled_and_collected() -> void:
	_drop(Vector2(20, 0), 3)
	await _physics_frames(20)
	assert_eq(_run.experience.xp, 3)
	assert_eq(_run.residue_pool.active.size(), 0)


func test_residue_out_of_range_stays() -> void:
	_drop(Vector2(100, 0), 3)
	await _physics_frames(10)
	assert_eq(_run.experience.xp, 0)
	assert_eq(_run.residue_pool.active.size(), 1)


func test_level_up_pauses_and_offers_three_choices() -> void:
	_run._on_residue_collected(5)
	assert_eq(_run.experience.level, 2)
	assert_true(_run.level_up_panel.visible)
	assert_eq(_run.level_up_panel.get_node("VBox/Choices").get_child_count(), 3)
	assert_true(_was_paused())


func test_choosing_applies_and_resumes() -> void:
	_run._on_residue_collected(5)
	var item: UpgradeData = _run.level_up_panel._items[0]
	var before := _run.player.loadout.level_of(item)
	_run.level_up_panel.choose(0)
	assert_eq(_run.player.loadout.level_of(item), before + 1)
	assert_false(get_tree().paused)
	assert_false(_run.level_up_panel.visible)


func test_several_levels_queue_up() -> void:
	_run._on_residue_collected(20)  # 5 + 15: two levels
	assert_eq(_run.experience.level, 3)
	_run.level_up_panel.choose(0)
	assert_true(_run.level_up_panel.visible, "second choice opens right away")
	_run.level_up_panel.choose(0)
	assert_false(_run.level_up_panel.visible)
	assert_false(get_tree().paused)


func test_describe_marks_new_items_and_next_level() -> void:
	var pistol: UpgradeData = load("res://data/weapons/pistol.tres")
	var previous := TranslationServer.get_locale()
	TranslationServer.set_locale("en")
	assert_eq(_run.level_up_panel.describe(pistol, 0), "Pistol (New)\nShoots the nearest enemy")
	assert_eq(_run.level_up_panel.describe(pistol, 1), "Pistol (Level 2)\nShoots the nearest enemy")
	TranslationServer.set_locale(previous)


func test_residues_are_capped_and_value_is_kept() -> void:
	var data := EnemyData.new()
	data.xp_value = 1
	for i in Run.MAX_RESIDUES + 5:
		_run.spawner.spawn(data, 1.0).take_hit(999.0)
	assert_eq(_run.residue_pool.active.size(), Run.MAX_RESIDUES)
	var total := 0
	for node in _run.residue_pool.active:
		total += (node as Residue).value
	assert_eq(total, Run.MAX_RESIDUES + 5)
