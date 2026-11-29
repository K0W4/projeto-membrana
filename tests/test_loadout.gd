extends GutTest


func _weapon(id: StringName, max_level: int = 2) -> WeaponData:
	var w := WeaponData.new()
	w.id = id
	w.max_level = max_level
	return w


func _passive(stat: PassiveData.Stat, value: float) -> PassiveData:
	var p := PassiveData.new()
	p.stat = stat
	p.value_per_level = value
	return p


func test_apply_adds_levels_until_max() -> void:
	var loadout := Loadout.new()
	var gun := _weapon(&"gun")
	assert_eq(loadout.level_of(gun), 0)
	loadout.apply(gun)
	loadout.apply(gun)
	loadout.apply(gun)
	assert_eq(loadout.level_of(gun), 2)
	assert_false(loadout.can_level(gun))


func test_apply_emits_changed() -> void:
	var loadout := Loadout.new()
	watch_signals(loadout)
	loadout.apply(_weapon(&"gun"))
	assert_signal_emitted(loadout, "changed")


func test_weapons_lists_only_weapons() -> void:
	var loadout := Loadout.new()
	var gun := _weapon(&"gun")
	loadout.apply(gun)
	loadout.apply(_passive(PassiveData.Stat.MAX_HP, 20.0))
	assert_eq(loadout.weapons(), [gun] as Array[WeaponData])


func test_passive_bonus_sums_levels() -> void:
	var loadout := Loadout.new()
	var hp := _passive(PassiveData.Stat.MAX_HP, 20.0)
	loadout.apply(hp)
	loadout.apply(hp)
	assert_eq(loadout.passive_bonus(PassiveData.Stat.MAX_HP), 40.0)
	assert_eq(loadout.passive_bonus(PassiveData.Stat.SAN_REGEN), 0.0)


func test_evolution_needs_all_bases_at_max() -> void:
	var loadout := Loadout.new()
	var a := _weapon(&"a")
	var b := _weapon(&"b")
	var evo := _weapon(&"evo", 1)
	evo.evolves_from.append(a)
	evo.evolves_from.append(b)
	loadout.apply(a)
	loadout.apply(a)
	loadout.apply(b)
	assert_false(loadout.evolution_ready(evo))
	loadout.apply(evo)
	assert_false(loadout.owns(evo), "applying an evolution that isn't ready does nothing")
	loadout.apply(b)
	assert_true(loadout.evolution_ready(evo))


func test_evolution_replaces_bases_for_good() -> void:
	var loadout := Loadout.new()
	var a := _weapon(&"a", 1)
	var b := _weapon(&"b", 1)
	var evo := _weapon(&"evo", 1)
	evo.evolves_from.append(a)
	evo.evolves_from.append(b)
	loadout.apply(a)
	loadout.apply(b)
	loadout.apply(evo)
	assert_eq(loadout.weapons(), [evo] as Array[WeaponData])
	assert_false(loadout.can_level(a), "consumed bases can't come back")
	assert_false(loadout.evolution_ready(evo))
