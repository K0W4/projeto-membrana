class_name Run
extends Node2D
## One run: owns the player, the world, the pools, XP and the run clock. Weapons,
## the spawner and the UI reach shared state through this node.

const ENEMY_SCENE := preload("res://scenes/enemies/enemy.tscn")
const PROJECTILE_SCENE := preload("res://scenes/weapons/projectile.tscn")
const RESIDUE_SCENE := preload("res://scenes/enemies/residue.tscn")

const MAX_RESIDUES := 400

@export var config: RunConfig

var elapsed := 0.0
var kills := 0
var boss: Enemy = null
var experience := Experience.new()
var enemy_pool: Pool
var projectile_pool: Pool
var residue_pool: Pool
var spawner: Spawner
var weapon_nodes: Dictionary[WeaponData, Weapon] = {}
var rng := RandomNumberGenerator.new()
var ended := false
var _pending_levels := 0

@onready var player: Player = $Player
@onready var ground: Ground = $Ground
@onready var hud: Hud = $UI/Hud
@onready var level_up_panel: LevelUpPanel = $UI/LevelUpPanel
@onready var results_panel: ResultsPanel = $UI/ResultsPanel


func _ready() -> void:
	GameInput.ensure_actions()
	player.setup(config)
	player.died.connect(end_run.bind(false))
	ground.setup(config.map, player)
	# Wire signals before prewarming so prewarmed nodes get connected too.
	enemy_pool = _make_pool(ENEMY_SCENE)
	projectile_pool = _make_pool(PROJECTILE_SCENE)
	residue_pool = _make_pool(RESIDUE_SCENE)
	residue_pool.created.connect(_on_residue_created)
	spawner = Spawner.new()
	add_child(spawner)
	spawner.setup(config.map, player, enemy_pool)
	spawner.enemy_killed.connect(_on_enemy_killed)
	spawner.boss_spawned.connect(_on_boss_spawned)
	enemy_pool.prewarm(300)
	projectile_pool.prewarm(100)
	residue_pool.prewarm(200)
	hud.run = self
	level_up_panel.chosen.connect(_on_upgrade_chosen)
	player.loadout.changed.connect(_sync_weapons)
	player.loadout.apply(config.starting_weapon)


func _physics_process(delta: float) -> void:
	elapsed += delta
	spawner.update(elapsed, delta)


func end_run(victory: bool) -> void:
	if ended:
		return
	ended = true
	get_tree().paused = true
	level_up_panel.hide()
	results_panel.show_results(victory, elapsed, kills, experience.level)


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
	if enemy.data.xp_value > 0:
		_drop_residue(enemy.global_position, enemy.data.xp_value)
	if enemy == boss:
		boss = null
		end_run(true)


## Past MAX_RESIDUES the value merges into the oldest drop, so a long run never
## piles up thousands of nodes and no XP is lost.
func _drop_residue(at: Vector2, value: int) -> void:
	if residue_pool.active.size() >= MAX_RESIDUES:
		(residue_pool.active[0] as Residue).value += value
		return
	var residue := residue_pool.acquire() as Residue
	residue.drop(at, value, player, residue_pool)


func _on_boss_spawned(new_boss: Enemy) -> void:
	boss = new_boss


func _on_residue_created(node: Node) -> void:
	(node as Residue).collected.connect(_on_residue_collected)


func _on_residue_collected(value: int) -> void:
	_pending_levels += experience.add(value)
	_open_level_up()


func _open_level_up() -> void:
	if ended or _pending_levels == 0 or level_up_panel.visible:
		return
	var choices := UpgradeRoller.roll(config.upgrades, player.loadout, rng)
	if choices.is_empty():  # everything is maxed
		_pending_levels = 0
		return
	get_tree().paused = true
	level_up_panel.show_choices(choices, player.loadout)


func _on_upgrade_chosen(item: UpgradeData) -> void:
	player.loadout.apply(item)
	_pending_levels -= 1
	get_tree().paused = false
	_open_level_up()
