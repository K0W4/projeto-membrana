class_name Element
extends RefCounted
## The five Elements. The oppression cycle is lore (spec §3.4); the damage numbers
## are ours and live in data/element_chart.tres.

## Order is fixed: .tres files store these as ints.
enum Type { NONE, SANGUE, MORTE, CONHECIMENTO, ENERGIA, MEDO }

## Each key oppresses its value. Medo is outside the cycle.
const OPPRESSES := {
	Type.MORTE: Type.SANGUE,
	Type.SANGUE: Type.CONHECIMENTO,
	Type.CONHECIMENTO: Type.ENERGIA,
	Type.ENERGIA: Type.MORTE,
}


static func oppresses(attacker: Type, defender: Type) -> bool:
	return OPPRESSES.get(attacker, -1) == defender
