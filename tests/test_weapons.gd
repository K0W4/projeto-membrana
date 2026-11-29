extends GutTest

const RUN_SCENE := preload("res://scenes/main/run.tscn")
const PISTOL := preload("res://data/weapons/pistol.tres")
const KNIFE := preload("res://data/weapons/knife.tres")

var _run: Run


func before_each() -> void:
	_run = add_child_autofree(RUN_SCENE.instantiate())
	_run.spawner.enabled = false


func _tough_enemy(offset: Vector2) -> Enemy:
	var data := EnemyData.new()
	data.max_hp = 1000.0
	data.speed = 0.0
	data.contact_dps = 0.0
	var enemy := _run.spawner.spawn(data, 1.0)
	enemy.global_position = _run.player.global_position + offset
	return enemy


func _physics_frames(count: int) -> void:
	for i in count:
		await get_tree().physics_frame


func _ritual(cost: float) -> WeaponData:
	var ritual := WeaponData.new()
	ritual.id = &"test_ritual"
	ritual.is_ritual = true
	ritual.san_cost = cost
	ritual.cooldown = 5.0
	ritual.speed = 100.0
	ritual.duration = 1.0
	ritual.scene = load("res://scenes/weapons/pistol.tscn")
	return ritual


func test_run_starts_with_the_pistol() -> void:
	assert_eq(_run.player.loadout.weapons(), [PISTOL] as Array[WeaponData])
	assert_true(_run.weapon_nodes.has(PISTOL))


func test_pistol_hits_the_nearest_enemy() -> void:
	var near := _tough_enemy(Vector2(40, 0))
	var far := _tough_enemy(Vector2(-150, 0))
	await _physics_frames(30)
	assert_lt(near.hp, 1000.0)
	assert_eq(far.hp, 1000.0)


func test_weapons_hold_fire_without_enemies() -> void:
	await _physics_frames(5)
	assert_eq(_run.weapon_nodes[PISTOL].shots, 0)


func test_knife_hits_only_what_is_in_front() -> void:
	_run.player.loadout.apply(KNIFE)
	_run.player.facing = Vector2.LEFT
	var front := _tough_enemy(Vector2(-20, 0))
	var behind := _tough_enemy(Vector2(60, 0))
	await _physics_frames(5)
	assert_lt(front.hp, 1000.0)
	assert_eq(behind.hp, 1000.0)


func test_ritual_spends_san_when_it_fires() -> void:
	_tough_enemy(Vector2(40, 0))
	var ritual := _ritual(30.0)
	_run.player.loadout.apply(ritual)
	await _physics_frames(2)
	assert_eq(_run.weapon_nodes[ritual].shots, 1)
	assert_almost_eq(_run.player.sanity.current, 70.0, 1.0)


func test_ritual_waits_for_san() -> void:
	_tough_enemy(Vector2(40, 0))
	_run.player.sanity.current = 0.0
	var ritual := _ritual(30.0)
	_run.player.loadout.apply(ritual)
	await _physics_frames(5)
	assert_eq(_run.weapon_nodes[ritual].shots, 0)
	_run.player.sanity.current = 100.0
	await _physics_frames(2)
	assert_eq(_run.weapon_nodes[ritual].shots, 1)


func test_basic_weapons_ignore_san() -> void:
	_tough_enemy(Vector2(40, 0))
	_run.player.sanity.current = 0.0
	await _physics_frames(2)
	assert_gt(_run.weapon_nodes[PISTOL].shots, 0)
	assert_lt(_run.player.sanity.current, 1.0)
