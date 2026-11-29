class_name Pool
extends Node
## Reuses nodes instead of creating and freeing them (spec §5.4). Pooled nodes must
## be CanvasItems. Idle nodes are hidden and PROCESS_MODE_DISABLED, which also takes
## physics objects out of the simulation (CollisionObject2D.disable_mode = REMOVE).

signal created(node: Node)

var scene: PackedScene
var active: Array[Node] = []
var _idle: Array[Node] = []


## Call from _process/_physics_process, not from physics callbacks (area_entered etc.) when the pooled scene is a physics object.
func acquire() -> Node:
	var node: Node = _idle.pop_back() if not _idle.is_empty() else _create()
	node.process_mode = Node.PROCESS_MODE_INHERIT
	node.set_process(true)
	node.set_physics_process(true)
	(node as CanvasItem).show()
	active.append(node)
	return node


## Safe inside physics callbacks: the physics change is deferred, and the node only
## becomes reusable after it.
func release(node: Node) -> void:
	if not active.has(node):
		return
	active.erase(node)  # ponytail: O(n) erase, swap-remove if the profiler flags it
	node.set_process(false)
	node.set_physics_process(false)
	(node as CanvasItem).hide()
	_park.call_deferred(node)


func prewarm(count: int) -> void:
	for i in count:
		var node := _create()
		node.process_mode = Node.PROCESS_MODE_DISABLED
		(node as CanvasItem).hide()
		_idle.append(node)


func _create() -> Node:
	var node := scene.instantiate()
	add_child(node)
	created.emit(node)
	return node


func _park(node: Node) -> void:
	node.process_mode = Node.PROCESS_MODE_DISABLED
	_idle.append(node)
