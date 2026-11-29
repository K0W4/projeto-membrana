class_name Targeting
extends RefCounted
## Target search for weapons.


static func nearest(from: Vector2, candidates: Array[Node]) -> Node2D:
	var best: Node2D = null
	var best_distance := INF
	for candidate in candidates:
		var node := candidate as Node2D
		var distance := from.distance_squared_to(node.global_position)
		if distance < best_distance:
			best_distance = distance
			best = node
	return best
