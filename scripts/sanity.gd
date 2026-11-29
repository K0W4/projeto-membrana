class_name Sanity
extends RefCounted
## SAN, used as mana (spec §3.3). Rituals spend it; it regenerates over time.

var maximum: float
var current: float
var regen_per_second: float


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
