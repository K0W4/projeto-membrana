extends GutTest

var _pool: Pool


func before_each() -> void:
	var scene := PackedScene.new()
	var template := Node2D.new()
	scene.pack(template)
	template.free()
	_pool = Pool.new()
	_pool.scene = scene
	add_child_autofree(_pool)


func test_acquire_creates_an_active_visible_child() -> void:
	watch_signals(_pool)
	var node := _pool.acquire() as Node2D
	assert_eq(node.get_parent(), _pool)
	assert_true(node.visible)
	assert_eq(_pool.active, [node] as Array[Node])
	assert_signal_emit_count(_pool, "created", 1)


func test_release_hides_and_reuses_next_frame() -> void:
	var node := _pool.acquire() as Node2D
	_pool.release(node)
	assert_false(node.visible)
	assert_eq(_pool.active.size(), 0)
	await get_tree().process_frame
	assert_eq(node.process_mode, Node.PROCESS_MODE_DISABLED)
	watch_signals(_pool)
	assert_same(_pool.acquire(), node)
	assert_signal_not_emitted(_pool, "created")
	assert_eq(node.process_mode, Node.PROCESS_MODE_INHERIT)


func test_double_release_is_ignored() -> void:
	var node := _pool.acquire()
	_pool.release(node)
	_pool.release(node)
	await get_tree().process_frame
	var first := _pool.acquire()
	var second := _pool.acquire()
	assert_same(first, node)
	assert_ne(second, node, "a node is handed out only once")


func test_prewarm_creates_idle_nodes() -> void:
	watch_signals(_pool)
	_pool.prewarm(5)
	assert_signal_emit_count(_pool, "created", 5)
	assert_eq(_pool.get_child_count(), 5)
	assert_eq(_pool.active.size(), 0)
	_pool.acquire()
	assert_eq(_pool.get_child_count(), 5, "acquire reuses a prewarmed node")
