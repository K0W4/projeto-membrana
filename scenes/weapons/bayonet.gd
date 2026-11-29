extends "res://scenes/weapons/knife.gd"
## Evolution of Pistola + Faca: every swing also fires data.amount piercing shots at
## the nearest enemy. Swings whenever any enemy exists, not only when one is in front.

const SHOT_RADIUS := 3.0
const SHOT_SPREAD := 0.15


func _has_target() -> bool:
	return not run.enemy_pool.active.is_empty()


func _fire(lvl: int) -> void:
	super(lvl)
	shoot_nearest(data.amount_at(lvl), SHOT_SPREAD, SHOT_RADIUS)
