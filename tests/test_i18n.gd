extends GutTest


func after_each() -> void:
	TranslationServer.set_locale("pt_BR")


func test_game_title_in_pt_br() -> void:
	TranslationServer.set_locale("pt_BR")
	assert_eq(tr("GAME_TITLE"), "Projeto Membrana")


func test_game_title_in_en() -> void:
	TranslationServer.set_locale("en")
	assert_eq(tr("GAME_TITLE"), "Project Membrana")
