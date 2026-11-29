class_name Run
extends Node2D
## One run: owns the player, the world, the pools and the run clock. Other nodes
## reach shared state (config, player, pools) through this node.

const ENEMY_SCENE := preload("res://scenes/enemies/enemy.tscn")

@export var config: RunConfig

var elapsed := 0.0
var kills := 0
var boss: Enemy = null
var enemy_pool: Pool
var spawner: Spawner

@onready var player: Player = $Player
@onready var ground: Ground = $Ground


func _ready() -> void:
	GameInput.ensure_actions()
	player.setup(config)
	ground.setup(config.map, player)
	# Wire signals before prewarming so prewarmed nodes get connected too.
	enemy_pool = _make_pool(ENEMY_SCENE)
	spawner = Spawner.new()
	add_child(spawner)
	spawner.setup(config.map, player, enemy_pool)
	spawner.enemy_killed.connect(_on_enemy_killed)
	spawner.boss_spawned.connect(_on_boss_spawned)
	enemy_pool.prewarm(300)


func _physics_process(delta: float) -> void:
	elapsed += delta
	spawner.update(elapsed, delta)


func _make_pool(scene: PackedScene) -> Pool:
	var pool := Pool.new()
	pool.scene = scene
	add_child(pool)
	return pool


func _on_enemy_killed(enemy: Enemy) -> void:
	kills += 1
	if enemy == boss:
		boss = null


func _on_boss_spawned(new_boss: Enemy) -> void:
	boss = new_boss
