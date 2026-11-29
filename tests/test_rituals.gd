extends GutTest

const RUN_SCENE := preload("res://scenes/main/run.tscn")
const PISTOL := preload("res://data/weapons/pistol.tres")
const ASH := preload("res://data/weapons/ash.tres")
const HOURGLASS := preload("res://data/weapons/hourglass.tres")
const FINAL_HOUR := preload("res://data/weapons/final_hour.tres")

var _run: Run


func before_each() -> void:
	_run = add_child_autofree(RUN_SCENE.instantiate())
	_run.spawner.enabled = false
	_run.weapon_nodes[PISTOL].process_mode = Node.PROCESS_MODE_DISABLED  # keep the pistol out of the way


func _tough_enemy(offset: Vector2) -> Enemy:
	var data := EnemyData.new()
	data.max_hp = 1000.0
	data.speed = 0.0
	data.contact_dps = 0.0
	var enemy := _run.spawner.spawn(data, 1.0)
	enemy.global_position = _run.player.global_position + offset
	return enemy


func _physics_frames(count: int) -> void:
	for i in count:
		await get_tree().physics_frame


func _zones() -> Array[DamageZone]:
	var zones: Array[DamageZone] = []
	for child in _run.get_children():
		if child is DamageZone:
			zones.append(child as DamageZone)
	return zones


func _max_out(item: WeaponData) -> void:
	for i in item.max_level:
		_run.player.loadout.apply(item)


func test_rituals_hold_fire_and_san_when_out_of_reach() -> void:
	_tough_enemy(Vector2(390, 0))  # beyond Cinza Lenta (70 × 4 = 280 px) and Ampulheta (40 px)
	_run.player.loadout.apply(ASH)
	_run.player.loadout.apply(HOURGLASS)
	await _physics_frames(3)
	assert_eq(_run.weapon_nodes[ASH].shots, 0)
	assert_eq(_run.weapon_nodes[HOURGLASS].shots, 0)
	assert_almost_eq(_run.player.sanity.current, _run.player.sanity.maximum, 0.5)


func test_rituals_are_morte_and_cost_san() -> void:
	for ritual: WeaponData in [ASH, HOURGLASS, FINAL_HOUR]:
		assert_true(ritual.is_ritual)
		assert_gt(ritual.san_cost, 0.0)
		assert_eq(ritual.element, Element.Type.MORTE)


func test_ash_pierces_through_a_line_of_enemies() -> void:
	var first := _tough_enemy(Vector2(20, 0))
	var second := _tough_enemy(Vector2(40, 0))
	_run.player.loadout.apply(ASH)
	await _physics_frames(60)
	assert_lt(first.hp, 1000.0)
	assert_lt(second.hp, 1000.0)


func test_hourglass_zone_hurts_only_inside() -> void:
	var inside := _tough_enemy(Vector2(-20, 0))
	var outside := _tough_enemy(Vector2(-200, 0))
	_run.player.loadout.apply(HOURGLASS)
	await _physics_frames(4)
	assert_eq(_zones().size(), 1)
	assert_lt(inside.hp, 1000.0)
	assert_eq(outside.hp, 1000.0)


func test_morte_hits_sangue_harder() -> void:
	var sangue := _tough_enemy(Vector2(-20, 0))
	sangue.data.element = Element.Type.SANGUE
	var neutral := _tough_enemy(Vector2(20, 0))
	neutral.data.element = Element.Type.NONE
	_run.player.loadout.apply(HOURGLASS)
	await _physics_frames(4)
	assert_almost_eq(1000.0 - sangue.hp, (1000.0 - neutral.hp) * 1.5, 0.01)


func test_evolution_offered_applied_and_bases_removed() -> void:
	_max_out(ASH)
	_max_out(HOURGLASS)
	var pool: Array[UpgradeData] = [ASH, HOURGLASS, FINAL_HOUR]
	assert_has(UpgradeRoller.roll(pool, _run.player.loadout, RandomNumberGenerator.new()), FINAL_HOUR)
	_run.player.loadout.apply(FINAL_HOUR)
	assert_true(_run.weapon_nodes.has(FINAL_HOUR))
	assert_false(_run.weapon_nodes.has(ASH))
	assert_false(_run.weapon_nodes.has(HOURGLASS))
	assert_eq(UpgradeRoller.offerable(pool, _run.player.loadout).size(), 0)


func test_final_hour_zone_follows_the_player() -> void:
	_tough_enemy(Vector2(10, 0))
	_max_out(ASH)
	_max_out(HOURGLASS)
	_run.player.loadout.apply(FINAL_HOUR)
	_run.player.sanity.current = _run.player.sanity.maximum
	await _physics_frames(2)
	var zones := _zones()
	assert_eq(zones.size(), 1)
	_run.player.global_position += Vector2(50, 30)
	await _physics_frames(2)
	assert_eq(zones[0].global_position, _run.player.global_position)


func test_cheap_ritual_does_not_starve_an_expensive_one() -> void:
	_tough_enemy(Vector2(-20, 0))  # in reach of both
	_run.player.loadout.apply(HOURGLASS)
	_run.player.loadout.apply(ASH)
	_run.player.sanity.current = 10.0  # enough for Ash (8), not for Ampulheta (18)
	_run.player.sanity.regen_per_second = 6.0
	await _physics_frames(120)
	assert_gt(_run.weapon_nodes[HOURGLASS].shots, 0, "Ampulheta must get SAN eventually")
