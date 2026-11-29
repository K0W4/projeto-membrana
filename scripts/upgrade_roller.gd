class_name UpgradeRoller
extends RefCounted
## Picks the level-up choices (spec §3.2): no duplicates, nothing maxed or consumed.
## Ready evolutions always show up first so the player can't miss them.

const CHOICES := 3


static func offerable(pool: Array[UpgradeData], loadout: Loadout) -> Array[UpgradeData]:
	var result: Array[UpgradeData] = []
	for item in pool:
		if item is WeaponData and (item as WeaponData).is_evolution():
			if loadout.evolution_ready(item as WeaponData):
				result.append(item)
		elif loadout.can_level(item):
			result.append(item)
	return result


static func roll(pool: Array[UpgradeData], loadout: Loadout, rng: RandomNumberGenerator, count: int = CHOICES) -> Array[UpgradeData]:
	var picks: Array[UpgradeData] = []
	var rest: Array[UpgradeData] = []
	for item in offerable(pool, loadout):
		if item is WeaponData and (item as WeaponData).is_evolution():
			picks.append(item)
		else:
			rest.append(item)
	while picks.size() < count and not rest.is_empty():
		picks.append(rest.pop_at(rng.randi_range(0, rest.size() - 1)))
	picks.resize(mini(picks.size(), count))
	return picks
