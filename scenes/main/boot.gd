extends Control
## Title screen until the hub exists (M5): title and a Play button.
## Also reads the dev flags (scripts/launch_flags.gd).

const RUN_SCENE := "res://scenes/main/run.tscn"
const STRESS_SCENE := "res://scenes/main/stress_test.tscn"

@onready var _play: Button = $PlayButton


func _ready() -> void:
	GameInput.ensure_actions()
	var flags := LaunchFlags.current()
	if flags.has("speed"):
		Engine.time_scale = clampf(float(flags["speed"]), 0.1, 10.0)
	if flags.has("stress"):
		get_tree().change_scene_to_file.call_deferred(STRESS_SCENE)
		return
	_play.pressed.connect(_on_play_pressed)
	_play.grab_focus()


func _on_play_pressed() -> void:
	get_tree().change_scene_to_file(RUN_SCENE)
