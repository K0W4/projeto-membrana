class_name Enemy
extends Area2D
## Pooled creature. Walks straight at its target; creatures with dash_interval > 0
## dash periodically. Emits died once when PV reaches 0; the spawner returns it to
## the pool. Doesn't monitor (cheaper): weapons and the player detect it.

signal died(enemy: Enemy)

var data: EnemyData
var hp := 0.0
var target: Node2D
var _dash_timer := 0.0
var _dash_left := 0.0

@onready var _shape: CircleShape2D = $CollisionShape2D.shape


func activate(enemy_data: EnemyData, at: Vector2, chase: Node2D, hp_multiplier: float) -> void:
	data = enemy_data
	hp = data.max_hp * hp_multiplier
	target = chase
	global_position = at
	_shape.radius = data.radius
	_dash_timer = data.dash_interval
	_dash_left = 0.0
	queue_redraw()


func take_hit(amount: float) -> void:
	if hp <= 0.0:
		return
	hp -= amount
	if hp <= 0.0:
		died.emit(self)


func _physics_process(delta: float) -> void:
	if target == null:
		return
	var speed := data.speed
	if data.dash_interval > 0.0:
		_dash_timer -= delta
		if _dash_timer <= 0.0:
			_dash_timer = data.dash_interval
			_dash_left = data.dash_duration
		if _dash_left > 0.0:
			_dash_left -= delta
			speed *= data.dash_speed_multiplier
	# ponytail: no separation between enemies, add a cheap push-apart if crowds look bad
	global_position += global_position.direction_to(target.global_position) * speed * delta


func _draw() -> void:
	if data == null:
		return
	if data.sides < 3:
		draw_circle(Vector2.ZERO, data.radius, data.color)
	else:
		draw_colored_polygon(regular_polygon(data.sides, data.radius), data.color)


static func regular_polygon(sides: int, radius: float) -> PackedVector2Array:
	var points := PackedVector2Array()
	for i in sides:
		points.append(Vector2.from_angle(TAU * i / sides - PI / 2.0) * radius)
	return points
