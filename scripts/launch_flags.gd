class_name LaunchFlags
extends RefCounted
## Dev flags. Web: URL query (index.html?stress&speed=4).
## Desktop: user args (godot --path . -- --stress --speed=4).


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
