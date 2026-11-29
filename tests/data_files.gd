## Test helper, not a test (GUT only runs files starting with "test_").
## Loads every .tres under res://data so tests can check all game data at once.
extends RefCounted

const DATA_DIR := "res://data"


static func all_resources() -> Array[Resource]:
	var result: Array[Resource] = []
	for path in _tres_paths(DATA_DIR):
		result.append(load(path))
	return result


static func _tres_paths(dir_path: String) -> Array[String]:
	var paths: Array[String] = []
	for file_name in DirAccess.get_files_at(dir_path):
		if file_name.get_extension() == "tres":
			paths.append(dir_path.path_join(file_name))
	for sub_dir in DirAccess.get_directories_at(dir_path):
		paths.append_array(_tres_paths(dir_path.path_join(sub_dir)))
	return paths
