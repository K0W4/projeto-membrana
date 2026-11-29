extends GutTest

const ACTIONS: Array[StringName] = [&"move_left", &"move_right", &"move_up", &"move_down"]


func _kinds(action: StringName) -> Dictionary:
	var kinds := {}
	for event in InputMap.action_get_events(action):
		kinds[event.get_class()] = true
	return kinds


func test_move_actions_have_keys_dpad_and_stick() -> void:
	GameInput.ensure_actions()
	for action in ACTIONS:
		assert_true(InputMap.has_action(action), "%s must exist" % action)
		assert_eq(InputMap.action_get_events(action).size(), 4, "%s: 2 keys + d-pad + stick" % action)
		var kinds := _kinds(action)
		assert_true(kinds.has("InputEventKey"))
		assert_true(kinds.has("InputEventJoypadButton"))
		assert_true(kinds.has("InputEventJoypadMotion"))


func test_ensure_actions_is_idempotent() -> void:
	GameInput.ensure_actions()
	GameInput.ensure_actions()
	assert_eq(InputMap.action_get_events(&"move_left").size(), 4)
