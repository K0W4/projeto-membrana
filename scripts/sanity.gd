class_name Sanity
extends RefCounted
## SAN, used as mana (spec §3.3). Rituals spend it; it regenerates over time.

var maximum: float
var current: float
var regen_per_second: float


## The ritual waiting for SAN. While set, other rituals wait, so a cheap ritual
## can't starve an expensive one. Weapon manages it.
var claimant: Object = null


func _init(max_value: float, regen: float) -> void:
	maximum = max_value
	current = max_value
	regen_per_second = regen


func try_spend(cost: float) -> bool:
	if current < cost:
		return false
	current -= cost
	return true


func tick(delta: float) -> void:
	current = minf(current + regen_per_second * delta, maximum)
