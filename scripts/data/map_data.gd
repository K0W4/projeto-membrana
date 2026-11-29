class_name MapData
extends Resource
## A map: floor colors, timed spawn phases and the boss.

@export var id: StringName
@export var name_key: String
@export var element: Element.Type = Element.Type.SANGUE
@export var ground_color_a: Color = Color.WHITE
@export var ground_color_b: Color = Color.WHITE
@export var phases: Array[SpawnPhase] = []  ## sorted by start_time
@export var boss: EnemyData
@export var boss_time: float = 1080.0  ## seconds
@export var max_enemies: int = 400


func phase_at(time: float) -> SpawnPhase:
	var current: SpawnPhase = null
	for phase in phases:
		if phase.start_time <= time:
			current = phase
	return current
