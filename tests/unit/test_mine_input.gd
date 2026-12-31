extends TestCase

var _requests: Array[Vector2] = []


func _start() -> MineInput:
	var input: MineInput = add(MineInput.new())
	listen(Events.mine_requested, func(at: Vector2) -> void: _requests.append(at))
	return input


func _push(event: InputEvent) -> void:
	get_viewport().push_input(event, true)


func _click(at: Vector2, pressed: bool, device: int = 0) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.position = at
	event.pressed = pressed
	event.device = device
	_push(event)


func _touch(at: Vector2, pressed: bool) -> void:
	var event := InputEventScreenTouch.new()
	event.position = at
	event.pressed = pressed
	_push(event)


## The requests made during a few frames, ignoring earlier ones.
func _requests_while_waiting() -> Array[Vector2]:
	_requests.clear()
	await physics_frames(5)
	return _requests


func test_a_click_requests_mining_at_once() -> void:
	_start()
	_click(Vector2(40, 50), true)
	assert_eq(_requests, [Vector2(40, 50)] as Array[Vector2])
	_click(Vector2(40, 50), false)


func test_holding_the_mouse_keeps_requesting_where_it_is_until_released() -> void:
	_start()
	_click(Vector2(40, 50), true)
	var motion := InputEventMouseMotion.new()
	motion.position = Vector2(60, 70)
	_push(motion)
	var held: Array[Vector2] = await _requests_while_waiting()
	assert_eq(held.size() >= 4, true, "repeats")
	assert_eq(held.back(), Vector2(60, 70))
	_click(Vector2(60, 70), false)
	assert_eq((await _requests_while_waiting()).size(), 0, "released")


func test_holding_a_finger_keeps_requesting_until_lifted() -> void:
	_start()
	_touch(Vector2(40, 50), true)
	var drag := InputEventScreenDrag.new()
	drag.position = Vector2(80, 50)
	_push(drag)
	assert_eq((await _requests_while_waiting()).back(), Vector2(80, 50))
	_touch(Vector2(80, 50), false)
	assert_eq((await _requests_while_waiting()).size(), 0)


func test_the_mouse_emulated_from_a_touch_is_ignored() -> void:
	_start()
	_click(Vector2(40, 50), true, InputEvent.DEVICE_ID_EMULATION)
	assert_eq((await _requests_while_waiting()).size(), 0)


func test_losing_focus_releases() -> void:
	var input := _start()
	_click(Vector2(40, 50), true)
	input.notification(NOTIFICATION_WM_WINDOW_FOCUS_OUT)
	assert_eq((await _requests_while_waiting()).size(), 0)
