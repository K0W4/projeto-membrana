extends Control
## Title screen until the hub exists (M5): title and a Play button.

const RUN_SCENE := "res://scenes/main/run.tscn"

@onready var _play: Button = $PlayButton


func _ready() -> void:
	GameInput.ensure_actions()
	_play.pressed.connect(_on_play_pressed)
	_play.grab_focus()


func _on_play_pressed() -> void:
	get_tree().change_scene_to_file(RUN_SCENE)
