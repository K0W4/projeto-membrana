class_name Loadout
extends RefCounted
## What the player owns and at which level: weapons, rituals, passives.
## Evolutions replace their bases, and consumed bases are never offered again.

signal changed

var _levels: Dictionary[UpgradeData, int] = {}
var _consumed: Dictionary[UpgradeData, bool] = {}


func level_of(item: UpgradeData) -> int:
	return _levels.get(item, 0)


func owns(item: UpgradeData) -> bool:
	return _levels.has(item)


func can_level(item: UpgradeData) -> bool:
	return not _consumed.has(item) and level_of(item) < item.max_level


func evolution_ready(evolution: WeaponData) -> bool:
	if owns(evolution) or _consumed.has(evolution):
		return false
	for base in evolution.evolves_from:
		if level_of(base) < base.max_level:
			return false
	return true


func apply(item: UpgradeData) -> void:
	if item is WeaponData and (item as WeaponData).is_evolution():
		var evolution := item as WeaponData
		if not evolution_ready(evolution):
			return
		for base in evolution.evolves_from:
			_levels.erase(base)
			_consumed[base] = true
	elif not can_level(item):
		return
	_levels[item] = level_of(item) + 1
	changed.emit()


func weapons() -> Array[WeaponData]:
	var result: Array[WeaponData] = []
	for item: UpgradeData in _levels:
		if item is WeaponData:
			result.append(item as WeaponData)
	return result


func passive_bonus(stat: PassiveData.Stat) -> float:
	var total := 0.0
	for item: UpgradeData in _levels:
		if item is PassiveData and (item as PassiveData).stat == stat:
			total += (item as PassiveData).value_per_level * _levels[item]
	return total
