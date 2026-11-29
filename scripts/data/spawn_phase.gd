class_name SpawnPhase
extends Resource
## One stretch of a map's waves. Lasts until the next phase starts.

@export var start_time: float = 0.0  ## seconds into the run
@export var enemies: Array[EnemyData] = []
@export var spawn_interval: float = 1.0  ## seconds between batches
@export var batch_size: int = 3
@export var hp_multiplier: float = 1.0
