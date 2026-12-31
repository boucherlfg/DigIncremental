extends TestCase

var _requests: Array[Vector2] = []


func _start() -> void:
	var taps := TapInput.new()
	taps.config = load("res://resources/mining_config.tres")
	add(taps)
	listen(Events.mine_requested, func(at: Vector2) -> void: _requests.append(at))


func _push(event: InputEvent) -> void:
	get_viewport().push_input(event, true)


func _touch(at: Vector2, pressed: bool) -> void:
	var event := InputEventScreenTouch.new()
	event.position = at
	event.pressed = pressed
	_push(event)


func _click(device: int) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.position = Vector2(40, 50)
	event.pressed = true
	event.device = device
	_push(event)


func test_a_click_requests_mining_once() -> void:
	_start()
	_click(0)
	_click(InputEvent.DEVICE_ID_EMULATION)
	assert_eq(_requests, [Vector2(40, 50)] as Array[Vector2])


func test_a_tap_requests_mining() -> void:
	_start()
	_touch(Vector2(40, 50), true)
	_touch(Vector2(42, 50), false)
	assert_eq(_requests, [Vector2(42, 50)] as Array[Vector2])


func test_a_drag_is_not_a_tap() -> void:
	_start()
	_touch(Vector2(40, 50), true)
	var drag := InputEventScreenDrag.new()
	drag.position = Vector2(80, 50)
	_push(drag)
	_touch(Vector2(40, 50), false)
	assert_eq(_requests.size(), 0)
