extends Weapon
## Ritual: opens a damage zone at the player's feet, only when an enemy is inside its
## radius. With follows_player the zone moves with the player (Hora Final evolution).

const ZONE_SCENE := preload("res://scenes/weapons/zone.tscn")

@export var follows_player := false


func _has_target() -> bool:
	var target := Targeting.nearest(global_position, run.enemy_pool.active)
	return target != null and global_position.distance_to(target.global_position) <= data.area_at(level())


func _fire(lvl: int) -> void:
	var zone := ZONE_SCENE.instantiate() as DamageZone
	run.add_child(zone)
	zone.start(self, global_position, data.area_at(lvl), data.duration, data.color, run.player if follows_player else null)
