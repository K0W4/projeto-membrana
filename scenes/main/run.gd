class_name Run
extends Node2D
## One run: owns the player, the world, the pools and the run clock. Other nodes
## reach shared state (config, player, pools) through this node.

const ENEMY_SCENE := preload("res://scenes/enemies/enemy.tscn")
const PROJECTILE_SCENE := preload("res://scenes/weapons/projectile.tscn")

@export var config: RunConfig

var elapsed := 0.0
var kills := 0
var boss: Enemy = null
var enemy_pool: Pool
var projectile_pool: Pool
var spawner: Spawner
var weapon_nodes: Dictionary[WeaponData, Weapon] = {}

@onready var player: Player = $Player
@onready var ground: Ground = $Ground


func _ready() -> void:
	GameInput.ensure_actions()
	player.setup(config)
	ground.setup(config.map, player)
	# Wire signals before prewarming so prewarmed nodes get connected too.
	enemy_pool = _make_pool(ENEMY_SCENE)
	projectile_pool = _make_pool(PROJECTILE_SCENE)
	spawner = Spawner.new()
	add_child(spawner)
	spawner.setup(config.map, player, enemy_pool)
	spawner.enemy_killed.connect(_on_enemy_killed)
	spawner.boss_spawned.connect(_on_boss_spawned)
	enemy_pool.prewarm(300)
	projectile_pool.prewarm(100)
	player.loadout.changed.connect(_sync_weapons)
	player.loadout.apply(config.starting_weapon)


func _physics_process(delta: float) -> void:
	elapsed += delta
	spawner.update(elapsed, delta)


func _make_pool(scene: PackedScene) -> Pool:
	var pool := Pool.new()
	pool.scene = scene
	add_child(pool)
	return pool


## One Weapon node per owned weapon. Evolved-away weapons lose their node.
func _sync_weapons() -> void:
	var owned := player.loadout.weapons()
	for weapon_data: WeaponData in weapon_nodes.keys():
		if not owned.has(weapon_data):
			weapon_nodes[weapon_data].queue_free()
			weapon_nodes.erase(weapon_data)
	for weapon_data in owned:
		if not weapon_nodes.has(weapon_data):
			var node := weapon_data.scene.instantiate() as Weapon
			node.setup(weapon_data, self)
			player.add_child(node)
			weapon_nodes[weapon_data] = node


func _on_enemy_killed(enemy: Enemy) -> void:
	kills += 1
	if enemy == boss:
		boss = null


func _on_boss_spawned(new_boss: Enemy) -> void:
	boss = new_boss
