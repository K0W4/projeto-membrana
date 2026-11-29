class_name Spawner
extends Node
## Spawns the map's creatures on a ring just outside the view, following the map's
## timed phases, plus the boss once at MapData.boss_time. Enemies left too far
## behind are moved back onto the ring instead of despawning.

signal enemy_killed(enemy: Enemy)
signal boss_spawned(boss: Enemy)

const SPAWN_RADIUS := 400.0  ## px; the 640x360 view's half-diagonal is ~367
const RECYCLE_DISTANCE := 650.0

var enabled := true
var map: MapData
var player: Node2D
var pool: Pool
var rng := RandomNumberGenerator.new()
var _timer := 0.0
var _boss_spawned := false


func setup(map_data: MapData, chase: Node2D, enemy_pool: Pool) -> void:
	map = map_data
	player = chase
	pool = enemy_pool
	pool.created.connect(_on_enemy_created)


func update(elapsed: float, delta: float) -> void:
	if not enabled:
		return
	if not _boss_spawned and map.boss != null and elapsed >= map.boss_time:
		_boss_spawned = true
		boss_spawned.emit(spawn(map.boss, 1.0))
	var phase := map.phase_at(elapsed)
	if phase == null or phase.enemies.is_empty():
		return
	_timer -= delta
	if _timer > 0.0:
		return
	_timer = phase.spawn_interval
	for i in phase.batch_size:
		if pool.active.size() >= map.max_enemies:
			break
		spawn(phase.enemies[rng.randi_range(0, phase.enemies.size() - 1)], phase.hp_multiplier)
	recycle_far()


func spawn(data: EnemyData, hp_multiplier: float) -> Enemy:
	var enemy := pool.acquire() as Enemy
	enemy.activate(data, _ring_point(), player, hp_multiplier)
	return enemy


func recycle_far() -> void:
	for node in pool.active:
		var enemy := node as Enemy
		if not enemy.data.is_boss and enemy.global_position.distance_to(player.global_position) > RECYCLE_DISTANCE:
			enemy.global_position = _ring_point()


func _ring_point() -> Vector2:
	return player.global_position + Vector2.from_angle(rng.randf() * TAU) * SPAWN_RADIUS


func _on_enemy_created(node: Node) -> void:
	(node as Enemy).died.connect(_on_enemy_died)


func _on_enemy_died(enemy: Enemy) -> void:
	pool.release(enemy)
	enemy_killed.emit(enemy)
