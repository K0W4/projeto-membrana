class_name Run
extends Node2D
## One run: owns the player, the world and the run clock. Other nodes reach shared
## state (config, player, pools) through this node.

@export var config: RunConfig

var elapsed := 0.0

@onready var player: Player = $Player
@onready var ground: Ground = $Ground


func _ready() -> void:
	GameInput.ensure_actions()
	player.setup(config)
	ground.setup(config.map, player)


func _physics_process(delta: float) -> void:
	elapsed += delta
