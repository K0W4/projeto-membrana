extends Weapon
## Fires data.amount projectiles at the nearest enemy, fanned out by `spread` radians.

@export var spread := 0.12


## Hold fire (and SAN) until the nearest enemy is within reach.
func _has_target() -> bool:
	var target := Targeting.nearest(global_position, run.enemy_pool.active)
	return target != null and global_position.distance_to(target.global_position) <= data.speed * data.duration


func _fire(lvl: int) -> void:
	var target := Targeting.nearest(global_position, run.enemy_pool.active)
	var aim := global_position.direction_to(target.global_position)
	var count := data.amount_at(lvl)
	for i in count:
		var offset := (i - (count - 1) / 2.0) * spread
		var projectile := run.projectile_pool.acquire() as Projectile
		projectile.launch(self, global_position, aim.rotated(offset), data.speed, data.area_at(lvl), data.pierce, data.duration, data.color, run.projectile_pool)
