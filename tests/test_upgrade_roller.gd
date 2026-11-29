extends GutTest


func _item(id: StringName, max_level: int = 3) -> PassiveData:
	var p := PassiveData.new()
	p.id = id
	p.max_level = max_level
	return p


func _pool(count: int) -> Array[UpgradeData]:
	var pool: Array[UpgradeData] = []
	for i in count:
		pool.append(_item(StringName("item_%d" % i)))
	return pool


func _rng(seed_value: int) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	return rng


func test_rolls_three_distinct_choices() -> void:
	var pool := _pool(8)
	for seed_value in 50:
		var choices := UpgradeRoller.roll(pool, Loadout.new(), _rng(seed_value))
		assert_eq(choices.size(), 3)
		var seen := {}
		for item in choices:
			assert_false(seen.has(item), "duplicate choice with seed %d" % seed_value)
			seen[item] = true


func test_never_offers_maxed_items() -> void:
	var pool := _pool(4)
	var loadout := Loadout.new()
	var maxed: UpgradeData = pool[0]
	for i in maxed.max_level:
		loadout.apply(maxed)
	for seed_value in 50:
		assert_does_not_have(UpgradeRoller.roll(pool, loadout, _rng(seed_value)), maxed)


func test_returns_fewer_when_pool_is_small() -> void:
	assert_eq(UpgradeRoller.roll(_pool(2), Loadout.new(), _rng(1)).size(), 2)
	assert_eq(UpgradeRoller.roll(_pool(0), Loadout.new(), _rng(1)).size(), 0)


func test_same_seed_same_choices() -> void:
	var pool := _pool(8)
	assert_eq(UpgradeRoller.roll(pool, Loadout.new(), _rng(7)), UpgradeRoller.roll(pool, Loadout.new(), _rng(7)))


func test_ready_evolution_is_always_offered_and_bases_are_not() -> void:
	var a := WeaponData.new()
	a.max_level = 1
	var b := WeaponData.new()
	b.max_level = 1
	var evo := WeaponData.new()
	evo.max_level = 1
	evo.evolves_from.append(a)
	evo.evolves_from.append(b)
	var pool: Array[UpgradeData] = [a, b, evo]
	pool.append_array(_pool(6))
	var loadout := Loadout.new()
	assert_does_not_have(UpgradeRoller.offerable(pool, loadout), evo)
	loadout.apply(a)
	loadout.apply(b)
	for seed_value in 20:
		var choices := UpgradeRoller.roll(pool, loadout, _rng(seed_value))
		assert_eq(choices[0], evo)
		assert_does_not_have(choices, a)
		assert_does_not_have(choices, b)
	loadout.apply(evo)
	var after := UpgradeRoller.offerable(pool, loadout)
	assert_does_not_have(after, evo)
	assert_does_not_have(after, a)
	assert_does_not_have(after, b)
