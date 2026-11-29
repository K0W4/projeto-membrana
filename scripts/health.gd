class_name Health
extends RefCounted
## PV. Emits died once when it reaches 0.

signal died

var maximum: float
var current: float


func _init(max_value: float) -> void:
	maximum = max_value
	current = max_value


func is_dead() -> bool:
	return current <= 0.0


func take_damage(amount: float) -> void:
	if is_dead() or amount <= 0.0:
		return
	current = maxf(current - amount, 0.0)
	if is_dead():
		died.emit()


## Raising the maximum also heals by the amount gained; lowering it clamps current.
func set_maximum(value: float) -> void:
	current = clampf(current + maxf(value - maximum, 0.0), 0.0, value)
	maximum = value
