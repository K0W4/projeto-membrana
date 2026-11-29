class_name LaunchFlags
extends RefCounted
## Dev flags. Web: URL query (index.html?stress&speed=4).
## Desktop: user args (godot --path . -- --stress --speed=4).

const BASE_PHYSICS_TICKS := 60


## Speeds the game up without making physics steps longer (so shots still hit).
static func apply_speed(value: float) -> void:
	var speed := clampf(value, 0.1, 10.0) if value > 0.0 else 1.0
	Engine.time_scale = speed
	Engine.physics_ticks_per_second = maxi(BASE_PHYSICS_TICKS, roundi(BASE_PHYSICS_TICKS * speed))
	Engine.max_physics_steps_per_frame = maxi(8, ceili(8 * speed))


static func parse(query: String) -> Dictionary:
	var result := {}
	for part in query.trim_prefix("?").split("&", false):
		var pair := part.split("=", true, 1)
		result[pair[0]] = pair[1] if pair.size() > 1 else ""
	return result


static func current() -> Dictionary:
	if OS.has_feature("web"):
		return parse(str(JavaScriptBridge.eval("window.location.search", true)))
	return parse("&".join(OS.get_cmdline_user_args()).replace("--", ""))
