class_name WeaponData
extends UpgradeData
## A weapon or ritual. Rituals spend san_cost each time they fire. Each behavior
## scene reads only the fields it needs. A weapon with evolves_from is an
## evolution: it is offered when all of those are at max level, and replaces them.

const MIN_COOLDOWN := 0.1

@export var scene: PackedScene  ## Weapon node that fires this weapon
@export var element: Element.Type = Element.Type.NONE
@export var is_ritual: bool = false
@export var san_cost: float = 0.0
@export var damage: float = 10.0
@export var damage_per_level: float = 5.0
@export var cooldown: float = 1.0  ## seconds
@export var cooldown_per_level: float = 0.0  ## seconds removed per level
@export var amount: int = 1  ## projectiles per shot
@export var amount_per_level: float = 0.0  ## 0.5 = +1 every two levels
@export var area: float = 16.0  ## px: projectile radius, slash reach or zone radius
@export var area_per_level: float = 0.0
@export var speed: float = 0.0  ## px/s, projectiles only
@export var duration: float = 0.0  ## s: projectile lifetime or zone duration
@export var pierce: int = 1  ## enemies hit before vanishing; -1 = infinite
@export var color: Color = Color.WHITE
## WeaponData only. Typed as the parent class: a script typing an array with
## itself makes a reference cycle that Godot reports as leaked at exit.
@export var evolves_from: Array[UpgradeData] = []


func damage_at(level: int) -> float:
	return damage + damage_per_level * (level - 1)


func cooldown_at(level: int) -> float:
	return maxf(cooldown - cooldown_per_level * (level - 1), MIN_COOLDOWN)


func amount_at(level: int) -> int:
	return amount + int(amount_per_level * (level - 1))


func area_at(level: int) -> float:
	return area + area_per_level * (level - 1)


func is_evolution() -> bool:
	return not evolves_from.is_empty()
