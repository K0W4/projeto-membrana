class_name PassiveData
extends UpgradeData
## A stat bonus. The player adds value_per_level × level to the stat.
## MOVE_SPEED, WEAPON_DAMAGE and RITUAL_DAMAGE are fractions (0.1 = +10%).

## Order is fixed: .tres files store these as ints.
enum Stat { MAX_HP, SAN_REGEN, PICKUP_RADIUS, MOVE_SPEED, WEAPON_DAMAGE, RITUAL_DAMAGE }

@export var stat: Stat = Stat.MAX_HP
@export var value_per_level: float = 0.0
