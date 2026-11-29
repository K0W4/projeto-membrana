extends GutTest

const DataFiles := preload("res://tests/data_files.gd")
const KEY_PROPERTIES: Array[String] = ["name_key", "description_key"]

var _previous_locale := ""


func before_each() -> void:
	_previous_locale = TranslationServer.get_locale()


func after_each() -> void:
	TranslationServer.set_locale(_previous_locale)


func test_game_title_in_pt_br() -> void:
	TranslationServer.set_locale("pt_BR")
	assert_eq(tr("GAME_TITLE"), "Projeto Membrana")


func test_game_title_in_en() -> void:
	TranslationServer.set_locale("en")
	assert_eq(tr("GAME_TITLE"), "Project Membrana")


func test_every_data_text_key_is_translated() -> void:
	for locale in ["pt_BR", "en"]:
		TranslationServer.set_locale(locale)
		for res in DataFiles.all_resources():
			for prop in KEY_PROPERTIES:
				if prop in res:
					var key: String = res.get(prop)
					assert_ne(key, "", "%s has an empty %s" % [res.resource_path, prop])
					assert_ne(tr(key), key, "%s: key %s is missing in %s" % [res.resource_path, key, locale])
