class_name Weapon
extends Node2D
## Base for every weapon and ritual (spec §3.3). Counts down its cooldown and fires
## when there is a target. Rituals also need SAN: without enough they wait and retry
## every frame, while basic weapons keep firing.

var data: WeaponData
var run: Run
var shots := 0  ## times fired; used by tests and the stress scene
var _cooldown_left := 0.0


func setup(weapon_data: WeaponData, owner_run: Run) -> void:
	data = weapon_data
	run = owner_run


func level() -> int:
	return maxi(run.player.loadout.level_of(data), 1)


func hit(enemy: Enemy) -> void:
	var bonus := run.player.damage_multiplier_for(data)
	enemy.take_hit(run.config.element_chart.damage(data.damage_at(level()), bonus, data.element, enemy.data.element))


## Fires `count` projectiles at the nearest enemy, fanned out by `spread` radians.
## Callers must ensure _has_target() is true (needs at least one enemy).
func shoot_nearest(count: int, spread: float, size: float) -> void:
	var target := Targeting.nearest(global_position, run.enemy_pool.active)
	var aim := global_position.direction_to(target.global_position)
	for i in count:
		var offset := (i - (count - 1) / 2.0) * spread
		var projectile := run.projectile_pool.acquire() as Projectile
		projectile.launch(self, global_position, aim.rotated(offset), data.speed, size, data.pierce, data.duration, data.color, run.projectile_pool)


func _physics_process(delta: float) -> void:
	_cooldown_left = maxf(_cooldown_left - delta, 0.0)
	if _cooldown_left > 0.0:
		return
	var sanity := run.player.sanity
	if not _has_target():
		if sanity.claimant == self:
			sanity.claimant = null
		return
	if data.is_ritual and not _take_san(sanity):
		return
	var lvl := level()
	_fire(lvl)
	shots += 1
	_cooldown_left = data.cooldown_at(lvl)


## Rituals spend SAN in turn: if another live ritual is waiting for SAN, wait too;
## if SAN is short, claim it so cheaper rituals can't take it first.
func _take_san(sanity: Sanity) -> bool:
	if is_instance_valid(sanity.claimant) and sanity.claimant != self:
		return false
	if not sanity.try_spend(data.san_cost):
		sanity.claimant = self
		return false
	sanity.claimant = null
	return true


## Override to hold fire (and SAN) until something is worth hitting.
func _has_target() -> bool:
	return not run.enemy_pool.active.is_empty()


## Override: create the attack. Runs only after the cooldown and SAN checks pass.
func _fire(_lvl: int) -> void:
	pass
