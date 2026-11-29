extends GutTest

const PLAYER_SCENE := preload("res://scenes/player/player.tscn")

var _player: Player


func before_all() -> void:
	GameInput.ensure_actions()


func before_each() -> void:
	_player = add_child_autofree(PLAYER_SCENE.instantiate())
	_player.setup(RunConfig.new())


func after_each() -> void:
	Input.action_release(&"move_right")


func _passive(stat: PassiveData.Stat, value: float) -> PassiveData:
	var p := PassiveData.new()
	p.stat = stat
	p.value_per_level = value
	return p


func test_starts_with_base_stats() -> void:
	assert_eq(_player.health.current, 100.0)
	assert_eq(_player.sanity.current, 100.0)
	assert_eq(_player.move_speed, 90.0)
	assert_eq(_player.pickup_radius, 32.0)


func test_moves_and_faces_input_direction() -> void:
	Input.action_press(&"move_right")
	simulate(_player, 10, 0.1)
	assert_almost_eq(_player.position.x, 90.0, 0.5)
	assert_eq(_player.facing, Vector2.RIGHT)


func test_max_hp_passive_raises_and_heals() -> void:
	_player.loadout.apply(_passive(PassiveData.Stat.MAX_HP, 20.0))
	assert_eq(_player.health.maximum, 120.0)
	assert_eq(_player.health.current, 120.0)


func test_percentage_passives() -> void:
	_player.loadout.apply(_passive(PassiveData.Stat.MOVE_SPEED, 0.1))
	_player.loadout.apply(_passive(PassiveData.Stat.RITUAL_DAMAGE, 0.2))
	assert_almost_eq(_player.move_speed, 99.0, 0.001)
	var ritual := WeaponData.new()
	ritual.is_ritual = true
	assert_almost_eq(_player.damage_multiplier_for(ritual), 1.2, 0.001)
	assert_eq(_player.damage_multiplier_for(WeaponData.new()), 1.0)


func test_san_regenerates_while_playing() -> void:
	_player.sanity.current = 50.0
	simulate(_player, 10, 0.1)
	assert_almost_eq(_player.sanity.current, 52.0, 0.01)
