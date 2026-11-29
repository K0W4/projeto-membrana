class_name Projectile
extends Area2D
## Pooled projectile. Flies straight, hits enemies until its pierce runs out
## (-1 = never), and returns to its pool when it expires.

var weapon: Weapon
var velocity := Vector2.ZERO
var pierce_left := 1
var time_left := 0.0
var radius := 2.0
var color := Color.WHITE
var _pool: Pool

@onready var _shape: CircleShape2D = $CollisionShape2D.shape


func _ready() -> void:
	area_entered.connect(_on_area_entered)


func launch(from_weapon: Weapon, at: Vector2, direction: Vector2, speed: float, size: float, pierce: int, lifetime: float, tint: Color, pool: Pool) -> void:
	weapon = from_weapon
	global_position = at
	velocity = direction * speed
	radius = size
	_shape.radius = size
	pierce_left = pierce
	time_left = lifetime
	color = tint
	_pool = pool
	queue_redraw()


func _physics_process(delta: float) -> void:
	global_position += velocity * delta
	time_left -= delta
	if time_left <= 0.0:
		_expire()


func _on_area_entered(area: Area2D) -> void:
	if pierce_left == 0 or not (area is Enemy):
		return
	if not is_instance_valid(weapon):  # the weapon evolved while this was in flight
		_expire()
		return
	weapon.hit(area as Enemy)
	if pierce_left > 0:
		pierce_left -= 1
		if pierce_left == 0:
			_expire()


func _expire() -> void:
	pierce_left = 0
	_pool.release(self)


func _draw() -> void:
	draw_circle(Vector2.ZERO, radius, color)
