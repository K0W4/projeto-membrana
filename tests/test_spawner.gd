extends GutTest

const ENEMY_SCENE := preload("res://scenes/enemies/enemy.tscn")

var _player: Node2D
var _pool: Pool
var _spawner: Spawner
var _map: MapData


func before_each() -> void:
	_player = add_child_autofree(Node2D.new())
	_player.global_position = Vector2(100, 50)
	_pool = Pool.new()
	_pool.scene = ENEMY_SCENE
	add_child_autofree(_pool)
	var creature := EnemyData.new()
	creature.max_hp = 5.0
	var phase := SpawnPhase.new()
	phase.enemies.append(creature)
	phase.spawn_interval = 1.0
	phase.batch_size = 3
	_map = MapData.new()
	_map.phases.append(phase)
	_map.max_enemies = 5
	_map.boss = EnemyData.new()
	_map.boss.is_boss = true
	_map.boss_time = 10.0
	_spawner = Spawner.new()
	add_child_autofree(_spawner)
	_spawner.setup(_map, _player, _pool)


func test_spawns_a_batch_on_the_ring() -> void:
	_spawner.update(0.0, 0.016)
	assert_eq(_pool.active.size(), 3)
	for node in _pool.active:
		var distance := (node as Enemy).global_position.distance_to(_player.global_position)
		assert_almost_eq(distance, Spawner.SPAWN_RADIUS, 0.01)


func test_waits_for_the_interval() -> void:
	_spawner.update(0.0, 0.016)
	_spawner.update(0.1, 0.5)
	assert_eq(_pool.active.size(), 3)


func test_respects_max_enemies() -> void:
	_spawner.update(0.0, 0.016)
	_spawner.update(1.0, 1.0)
	_spawner.update(2.0, 1.0)
	assert_eq(_pool.active.size(), 5)


func test_spawns_boss_once_at_boss_time() -> void:
	watch_signals(_spawner)
	_spawner.update(9.0, 0.016)
	assert_signal_not_emitted(_spawner, "boss_spawned")
	_spawner.update(10.0, 0.016)
	_spawner.update(11.0, 0.016)
	assert_signal_emit_count(_spawner, "boss_spawned", 1)


func test_disabled_spawner_does_nothing() -> void:
	_spawner.enabled = false
	_spawner.update(100.0, 1.0)
	assert_eq(_pool.active.size(), 0)


func test_killed_enemy_goes_back_to_pool() -> void:
	watch_signals(_spawner)
	var enemy := _spawner.spawn(_map.phases[0].enemies[0], 1.0)
	enemy.take_hit(999.0)
	assert_signal_emitted(_spawner, "enemy_killed")
	assert_eq(_pool.active.size(), 0)


func test_far_enemies_are_moved_back_to_the_ring() -> void:
	var enemy := _spawner.spawn(_map.phases[0].enemies[0], 1.0)
	enemy.global_position = _player.global_position + Vector2(2000, 0)
	_spawner.recycle_far()
	assert_almost_eq(enemy.global_position.distance_to(_player.global_position), Spawner.SPAWN_RADIUS, 0.01)


func test_boss_is_never_recycled() -> void:
	var boss := _spawner.spawn(_map.boss, 1.0)
	boss.global_position = _player.global_position + Vector2(2000, 0)
	_spawner.recycle_far()
	assert_almost_eq(boss.global_position.distance_to(_player.global_position), 2000.0, 0.01)
