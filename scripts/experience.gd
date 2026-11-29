class_name Experience
extends RefCounted
## Resíduo paranormal collected (XP) and the current level.

var level := 1
var xp := 0


## XP needed to go from for_level to for_level + 1.
static func xp_to_next(for_level: int) -> int:
	return 5 + 10 * (for_level - 1)  # ponytail: linear curve, retune in playtests


## Adds XP and returns how many levels were gained.
func add(amount: int) -> int:
	xp += amount
	var gained := 0
	while xp >= xp_to_next(level):
		xp -= xp_to_next(level)
		level += 1
		gained += 1
	return gained
