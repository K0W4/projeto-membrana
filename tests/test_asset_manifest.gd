extends GutTest

const MANIFEST_PATH := "res://assets/manifest.csv"
const HEADER := "path,author,source_url,license,ai,authorization_ref,notes"
const IGNORED_EXTENSIONS: Array[String] = ["import", "gitkeep"]


func test_manifest_has_expected_header() -> void:
	var file := FileAccess.open(MANIFEST_PATH, FileAccess.READ)
	assert_not_null(file, "assets/manifest.csv must exist")
	if file == null:
		return
	assert_eq(file.get_line().strip_edges(), HEADER)


func test_every_asset_is_listed_in_manifest() -> void:
	var listed := _read_manifest_paths()
	var missing: Array[String] = []
	for asset_path in _list_asset_files("res://assets"):
		if not listed.has(asset_path):
			missing.append(asset_path)
	assert_eq(missing, [] as Array[String], "Add these to assets/manifest.csv: %s" % [missing])


func _read_manifest_paths() -> Dictionary:
	var paths := {}
	var file := FileAccess.open(MANIFEST_PATH, FileAccess.READ)
	if file == null:
		return paths
	file.get_csv_line()  # header
	while not file.eof_reached():
		var row := file.get_csv_line()
		if row.size() > 0 and row[0] != "":
			paths[row[0]] = true
	return paths


func _list_asset_files(dir_path: String) -> Array[String]:
	var files: Array[String] = []
	for file_name in DirAccess.get_files_at(dir_path):
		if file_name == "manifest.csv" or file_name.get_extension() in IGNORED_EXTENSIONS:
			continue
		files.append(dir_path.path_join(file_name).trim_prefix("res://"))
	for sub_dir in DirAccess.get_directories_at(dir_path):
		files.append_array(_list_asset_files(dir_path.path_join(sub_dir)))
	return files
