class_name RunConfig
extends Resource
## Everything a run needs: map, multipliers, starting weapon, the level-up pool and
## the player's base stats (classes replace these in M5).

@export var map: MapData
@export var element_chart: ElementChart
@export var starting_weapon: WeaponData
@export var upgrades: Array[UpgradeData] = []

@export_group("Player base stats")
@export var base_max_hp: float = 100.0
@export var base_max_san: float = 100.0
@export var base_san_regen: float = 2.0  ## SAN per second
@export var base_move_speed: float = 90.0  ## px/s
@export var base_pickup_radius: float = 32.0  ## px
