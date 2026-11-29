extends GutTest

const DataFiles := preload("res://tests/data_files.gd")
const RUN_SCENE := preload("res://scenes/main/run.tscn")
const PISTOL := preload("res://data/weapons/pistol.tres")
const KNIFE := preload("res://data/weapons/knife.tres")
const BAYONET := preload("res://data/weapons/bayonet.tres")

const WEAPON_MAX_LEVEL := 8
const PASSIVE_MAX_LEVEL := 5


func _data_of(type: Script) -> Array[Resource]:
	var result: Array[Resource] = []
	for res in DataFiles.all_resources():
		if is_instance_of(res, type):
			result.append(res)
	return result


func test_max_levels_follow_the_spec() -> void:
	for res in _data_of(WeaponData):
		var weapon := res as WeaponData
		var expected := 1 if weapon.is_evolution() else WEAPON_MAX_LEVEL
		assert_eq(weapon.max_level, expected, "%s max_level" % weapon.id)
	for res in _data_of(PassiveData):
		assert_eq((res as PassiveData).max_level, PASSIVE_MAX_LEVEL, "%s max_level" % (res as PassiveData).id)


func test_each_item_belongs_to_at_most_one_recipe() -> void:
	var seen := {}
	for res in _data_of(WeaponData):
		for base in (res as WeaponData).evolves_from:
			assert_false(seen.has(base), "%s is in two evolution recipes" % base.id)
			seen[base] = true


func test_evolution_bases_are_weapons() -> void:
	# Loadout consumes evolution bases; a passive base would silently lose its bonus.
	for res in _data_of(WeaponData):
		for base in (res as WeaponData).evolves_from:
			assert_true(base is WeaponData, "%s: evolves_from must hold WeaponData only" % (res as WeaponData).id)


func test_bayonet_recipe_is_pistol_and_knife() -> void:
	assert_eq(BAYONET.evolves_from.size(), 2)
	assert_has(BAYONET.evolves_from, PISTOL)
	assert_has(BAYONET.evolves_from, KNIFE)


func _run_with_bayonet() -> Run:
	var run: Run = add_child_autofree(RUN_SCENE.instantiate())
	run.spawner.enabled = false
	for i in KNIFE.max_level:
		run.player.loadout.apply(KNIFE)
	while run.player.loadout.can_level(PISTOL):
		run.player.loadout.apply(PISTOL)
	return run


func test_bayonet_is_offered_and_replaces_pistol_and_knife() -> void:
	var run := _run_with_bayonet()
	var pool: Array[UpgradeData] = [PISTOL, KNIFE, BAYONET]
	assert_has(UpgradeRoller.roll(pool, run.player.loadout, RandomNumberGenerator.new()), BAYONET)
	run.player.loadout.apply(BAYONET)
	assert_true(run.weapon_nodes.has(BAYONET))
	assert_false(run.weapon_nodes.has(PISTOL))
	assert_false(run.weapon_nodes.has(KNIFE))


func test_bayonet_slashes_and_shoots() -> void:
	var run := _run_with_bayonet()
	run.player.loadout.apply(BAYONET)
	run.player.facing = Vector2.LEFT
	var data := EnemyData.new()
	data.max_hp = 1000.0
	data.speed = 0.0
	data.contact_dps = 0.0
	var front := run.spawner.spawn(data, 1.0)
	front.global_position = run.player.global_position + Vector2(-20, 0)
	for i in 45:  # first swing fires before the hitbox overlap registers; wait for the second (0.6s cooldown)
		await get_tree().physics_frame
	assert_gt(run.weapon_nodes[BAYONET].shots, 0)
	assert_lt(front.hp, 1000.0)
	assert_gt(run.projectile_pool.active.size(), 0, "the swing also fires shots")
