class_name Residue
extends Node2D
## Pooled XP drop (resíduo paranormal). Flies to the player once inside the pickup
## radius and is collected on touch. Distance checks only, no physics.

signal collected(value: int)

const COLLECT_DISTANCE := 8.0
const MAGNET_SPEED := 220.0  ## faster than the player can ever run

var value := 1
var player: Player
var _pool: Pool
var _magnet := false


func drop(at: Vector2, amount: int, target: Player, pool: Pool) -> void:
	global_position = at
	value = amount
	player = target
	_pool = pool
	_magnet = false


func _physics_process(delta: float) -> void:
	var distance := global_position.distance_to(player.global_position)
	if distance <= player.pickup_radius:
		_magnet = true
	if _magnet:
		global_position = global_position.move_toward(player.global_position, MAGNET_SPEED * delta)
	if distance <= COLLECT_DISTANCE:
		_pool.release(self)  # first, so it can't be collected twice
		collected.emit(value)


func _draw() -> void:
	draw_colored_polygon(PackedVector2Array([Vector2(0, -3), Vector2(2, 0), Vector2(0, 3), Vector2(-2, 0)]), Palette.RESIDUE)
