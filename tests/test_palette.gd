extends GutTest

const DataFiles := preload("res://tests/data_files.gd")
const HEX_PATH := "res://docs/art/resurrect-64.hex"


func _allowed() -> Dictionary:
	var allowed := {}
	var file := FileAccess.open(HEX_PATH, FileAccess.READ)
	assert_not_null(file, "docs/art/resurrect-64.hex must exist")
	if file == null:
		return allowed
	while not file.eof_reached():
		var line := file.get_line().strip_edges()
		if line != "":
			allowed[Color(line).to_html(false)] = true
	return allowed


func test_palette_file_has_64_colors() -> void:
	assert_eq(_allowed().size(), 64)


func test_palette_constants_come_from_resurrect_64() -> void:
	var allowed := _allowed()
	var constants: Dictionary = (load("res://scripts/palette.gd") as GDScript).get_script_constant_map()
	assert_gt(constants.size(), 0, "scripts/palette.gd must define colors")
	for const_name in constants:
		var value: Variant = constants[const_name]
		if value is Color:
			assert_true(allowed.has((value as Color).to_html(false)), "Palette.%s is not in Resurrect 64" % const_name)


func test_data_colors_come_from_resurrect_64() -> void:
	var allowed := _allowed()
	for res in DataFiles.all_resources():
		for prop in res.get_property_list():
			if prop["type"] == TYPE_COLOR and prop["usage"] & PROPERTY_USAGE_STORAGE:
				var color: Color = res.get(prop["name"])
				assert_true(allowed.has(color.to_html(false)), "%s: %s = #%s is not in Resurrect 64" % [res.resource_path, prop["name"], color.to_html(false)])
