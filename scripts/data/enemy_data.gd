class_name EnemyData
extends Resource
## A creature type. Drawn as a circle (sides 0) or a regular polygon.

@export var id: StringName
@export var name_key: String
@export var element: Element.Type = Element.Type.SANGUE
@export var max_hp: float = 10.0
@export var speed: float = 40.0  ## px/s
@export var contact_dps: float = 10.0  ## PV per second while touching the player
@export var xp_value: int = 1
@export var radius: float = 6.0  ## px
@export var sides: int = 0
@export var color: Color = Color.WHITE
@export var is_boss: bool = false
@export var dash_interval: float = 0.0  ## s between dashes; 0 = never dashes
@export var dash_duration: float = 0.5
@export var dash_speed_multiplier: float = 3.0
