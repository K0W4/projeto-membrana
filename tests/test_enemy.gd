extends GutTest

const ENEMY_SCENE := preload("res://scenes/enemies/enemy.tscn")

var _enemy: Enemy
var _target: Node2D
var _data: EnemyData


func before_each() -> void:
	_data = EnemyData.new()
	_data.max_hp = 10.0
	_data.speed = 40.0
	_data.radius = 7.0
	_target = add_child_autofree(Node2D.new())
	_target.global_position = Vector2(1000, 0)
	_enemy = add_child_autofree(ENEMY_SCENE.instantiate())
	_enemy.activate(_data, Vector2.ZERO, _target, 2.0)


func test_activate_configures_from_data() -> void:
	assert_eq(_enemy.hp, 20.0)
	assert_eq(_enemy.global_position, Vector2.ZERO)
	assert_eq((_enemy.get_node("CollisionShape2D").shape as CircleShape2D).radius, 7.0)


func test_shapes_are_not_shared_between_enemies() -> void:
	var other: Enemy = add_child_autofree(ENEMY_SCENE.instantiate())
	assert_ne(other.get_node("CollisionShape2D").shape, _enemy.get_node("CollisionShape2D").shape)


func test_died_is_emitted_once() -> void:
	watch_signals(_enemy)
	_enemy.take_hit(15.0)
	assert_signal_not_emitted(_enemy, "died")
	_enemy.take_hit(15.0)
	_enemy.take_hit(15.0)
	assert_signal_emit_count(_enemy, "died", 1)


func test_walks_toward_target() -> void:
	simulate(_enemy, 10, 0.1)
	assert_almost_eq(_enemy.global_position.x, 40.0, 0.01)


func test_dash_multiplies_speed() -> void:
	_data.dash_interval = 4.0
	_data.dash_duration = 0.5
	_data.dash_speed_multiplier = 3.0
	_enemy.activate(_data, Vector2.ZERO, _target, 1.0)
	_enemy._dash_timer = 0.0
	simulate(_enemy, 1, 0.1)
	assert_almost_eq(_enemy.global_position.x, 12.0, 0.01)


func test_regular_polygon() -> void:
	var points := Enemy.regular_polygon(4, 10.0)
	assert_eq(points.size(), 4)
	assert_almost_eq(points[0].distance_to(Vector2(0, -10)), 0.0, 0.001)
