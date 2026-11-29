extends Weapon
## Fires data.amount projectiles at the nearest enemy, fanned out by `spread` radians.

@export var spread := 0.12


## Hold fire (and SAN) until the nearest enemy is within reach.
func _has_target() -> bool:
	var target := Targeting.nearest(global_position, run.enemy_pool.active)
	return target != null and global_position.distance_to(target.global_position) <= data.speed * data.duration


func _fire(lvl: int) -> void:
	shoot_nearest(data.amount_at(lvl), spread, data.area_at(lvl))
