extends Node
## Dev-only (its label isn't player-facing, so it isn't translated).
## Keeps TARGET_ENEMIES unkillable enemies on an invulnerable player with every base
## weapon at max level, then measures fps for MEASURE_SECONDS after a warmup.
## Open with ?stress on the web build, or `godot --path . -- --stress` on desktop.

const RUN_SCENE := preload("res://scenes/main/run.tscn")
const TARGET_ENEMIES := 300
const WARMUP_SECONDS := 5.0
const MEASURE_SECONDS := 30.0
const ENEMY_HP_MULTIPLIER := 100000.0  ## nobody dies, so the count stays at 300

var run: Run
var result := ""
var _label: Label
var _start_msec := 0
var _frames := 0
var _min_fps := 1000


func _ready() -> void:
	run = RUN_SCENE.instantiate()
	add_child(run)
	run.spawner.enabled = false
	run.player.invulnerable = true
	for item in run.config.upgrades:
		if item is WeaponData and not (item as WeaponData).is_evolution():
			while run.player.loadout.can_level(item):
				run.player.loadout.apply(item)
	var layer := CanvasLayer.new()
	layer.layer = 10
	add_child(layer)
	_label = Label.new()
	_label.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	_label.position = Vector2(4, 50)
	layer.add_child(_label)
	_start_msec = Time.get_ticks_msec()


func _process(_delta: float) -> void:
	var kinds := run.config.map.phases[-1].enemies
	while run.enemy_pool.active.size() < TARGET_ENEMIES:
		run.spawner.spawn(kinds[randi() % kinds.size()], ENEMY_HP_MULTIPLIER)
	var seconds := (Time.get_ticks_msec() - _start_msec) / 1000.0
	var fps := int(Engine.get_frames_per_second())
	if seconds > WARMUP_SECONDS and result == "":
		_frames += 1
		_min_fps = mini(_min_fps, fps)
		if seconds >= WARMUP_SECONDS + MEASURE_SECONDS:
			result = "STRESS_RESULT avg=%.1f min=%d enemies=%d" % [_frames / MEASURE_SECONDS, _min_fps, run.enemy_pool.active.size()]
			print(result)
	_label.text = "FPS %d | enemies %d | %s" % [fps, run.enemy_pool.active.size(), result if result != "" else "measuring..."]
