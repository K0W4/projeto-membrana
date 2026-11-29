extends GutTest


func test_main_scene_shows_title_key() -> void:
	var main_scene_path: String = ProjectSettings.get_setting("application/run/main_scene", "")
	assert_ne(main_scene_path, "", "application/run/main_scene must be set")
	var scene: PackedScene = load(main_scene_path)
	assert_not_null(scene, "main scene must load")
	var boot: Node = add_child_autofree(scene.instantiate())
	var title: Label = boot.get_node("Title")
	assert_eq(title.text, "GAME_TITLE")


func test_boot_has_play_button() -> void:
	var boot: Node = add_child_autofree(load("res://scenes/main/boot.tscn").instantiate())
	var play: Button = boot.get_node("PlayButton")
	assert_eq(play.text, "PLAY")
