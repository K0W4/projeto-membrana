class_name ResultsPanel
extends PanelContainer
## End of run: victory or defeat, time, kills, level, and Play again.
## Keeps running while the tree is paused.

@onready var title_label: Label = $VBox/Title
@onready var stats_label: Label = $VBox/Stats
@onready var _again: Button = $VBox/PlayAgain


func _ready() -> void:
	_again.pressed.connect(_on_again_pressed)


func show_results(victory: bool, elapsed: float, kills: int, level: int) -> void:
	title_label.text = "RESULT_VICTORY" if victory else "RESULT_DEFEAT"
	stats_label.text = "\n".join([
		tr("RESULT_TIME") % Hud.format_time(elapsed),
		tr("RESULT_KILLS") % kills,
		tr("RESULT_LEVEL") % level,
	])
	show()
	_again.grab_focus()


func _on_again_pressed() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()
