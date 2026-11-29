extends GutTest


func _node_at(at: Vector2) -> Node2D:
	var node: Node2D = add_child_autofree(Node2D.new())
	node.global_position = at
	return node


func test_nearest_picks_the_closest() -> void:
	var far := _node_at(Vector2(100, 0))
	var near := _node_at(Vector2(-10, 5))
	var candidates: Array[Node] = [far, near]
	assert_eq(Targeting.nearest(Vector2.ZERO, candidates), near)


func test_nearest_of_nothing_is_null() -> void:
	assert_null(Targeting.nearest(Vector2.ZERO, [] as Array[Node]))
