class_name Player
extends Node2D
## The agent. Moves with GameInput, owns PV (Health), SAN (Sanity) and the Loadout,
## and turns passive levels into stats.

signal died

const RADIUS := 6.0

var config: RunConfig
var health: Health
var sanity: Sanity
var loadout := Loadout.new()
var move_speed := 0.0
var pickup_radius := 0.0
var weapon_damage_multiplier := 1.0
var ritual_damage_multiplier := 1.0
var facing := Vector2.RIGHT

@onready var _hurtbox: Area2D = $Hurtbox


func setup(run_config: RunConfig) -> void:
	config = run_config
	health = Health.new(config.base_max_hp)
	sanity = Sanity.new(config.base_max_san, config.base_san_regen)
	health.died.connect(died.emit)
	loadout.changed.connect(_apply_passives)
	_apply_passives()


func damage_multiplier_for(weapon: WeaponData) -> float:
	return ritual_damage_multiplier if weapon.is_ritual else weapon_damage_multiplier


func _physics_process(delta: float) -> void:
	if health == null:
		return
	var input := GameInput.move_vector()
	if input != Vector2.ZERO:
		facing = input.normalized()
	position += input * move_speed * delta
	sanity.tick(delta)


func _apply_passives() -> void:
	health.set_maximum(config.base_max_hp + loadout.passive_bonus(PassiveData.Stat.MAX_HP))
	sanity.regen_per_second = config.base_san_regen + loadout.passive_bonus(PassiveData.Stat.SAN_REGEN)
	pickup_radius = config.base_pickup_radius + loadout.passive_bonus(PassiveData.Stat.PICKUP_RADIUS)
	move_speed = config.base_move_speed * (1.0 + loadout.passive_bonus(PassiveData.Stat.MOVE_SPEED))
	weapon_damage_multiplier = 1.0 + loadout.passive_bonus(PassiveData.Stat.WEAPON_DAMAGE)
	ritual_damage_multiplier = 1.0 + loadout.passive_bonus(PassiveData.Stat.RITUAL_DAMAGE)


func _draw() -> void:
	draw_circle(Vector2.ZERO, RADIUS, Palette.PLAYER)
