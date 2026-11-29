class_name ElementChart
extends Resource
## Damage multipliers between Elements. Tuned in playtests (M4).

@export var oppressor_multiplier: float = 1.5
@export var oppressed_multiplier: float = 0.75


func multiplier(attacker: Element.Type, defender: Element.Type) -> float:
	if Element.oppresses(attacker, defender):
		return oppressor_multiplier
	if Element.oppresses(defender, attacker):
		return oppressed_multiplier
	return 1.0


func damage(base: float, bonus_multiplier: float, attacker: Element.Type, defender: Element.Type) -> float:
	return base * bonus_multiplier * multiplier(attacker, defender)
