class_name DamageZone
extends Area2D
## Circle that hits every enemy inside it, then again every TICK seconds, and frees
## itself after its lifetime. Only a few exist at once (one per cast), so it isn't
## pooled.

const TICK := 0.5

var weapon: Weapon
var radius := 16.0
var time_left := 0.0
var color := Color.WHITE
var follow: Node2D
var _tick_left := 0.0

@onready var _shape: CircleShape2D = $CollisionShape2D.shape


func start(from_weapon: Weapon, at: Vector2, size: float, lifetime: float, tint: Color, follow_target: Node2D) -> void:
	weapon = from_weapon
	global_position = at
	radius = size
	_shape.radius = size
	time_left = lifetime
	color = tint
	follow = follow_target
	queue_redraw()


func _physics_process(delta: float) -> void:
	if not is_instance_valid(weapon):  # its weapon evolved away
		queue_free()
		return
	if follow != null:
		global_position = follow.global_position
	time_left -= delta
	if time_left <= 0.0:
		queue_free()
		return
	_tick_left -= delta
	if _tick_left > 0.0:
		return
	var hit_any := false
	for area in get_overlapping_areas():
		if area is Enemy:
			weapon.hit(area as Enemy)
			hit_any = true
	if hit_any:  # with nobody inside, keep checking every frame
		_tick_left = TICK


func _draw() -> void:
	draw_circle(Vector2.ZERO, radius, Color(color, 0.25))
	draw_arc(Vector2.ZERO, radius, 0.0, TAU, 32, color, 1.0)
