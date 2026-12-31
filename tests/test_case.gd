class_name TestCase
extends Node
## Base class for tests. Methods named `test_*` are run, each on a fresh instance.

var failures: PackedStringArray = []
var assertions: int = 0

var _connections: Array[Array] = []


func assert_eq(actual: Variant, expected: Variant, message: String = "") -> void:
	assertions += 1
	if actual != expected:
		failures.append("expected %s, got %s %s" % [expected, actual, message])


## Adds a node under the test so it is freed with it.
func add(node: Node) -> Node:
	add_child(node)
	return node


## Connects to an event for the duration of the test only.
func listen(event: Signal, callback: Callable) -> void:
	event.connect(callback)
	_connections.append([event, callback])


func _exit_tree() -> void:
	for connection in _connections:
		var event: Signal = connection[0]
		event.disconnect(connection[1])


## Lets the physics simulation advance.
func physics_frames(count: int) -> void:
	for i in count:
		await get_tree().physics_frame
