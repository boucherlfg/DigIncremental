extends TestCase


func _touch(finger: int, at: Vector2, pressed: bool) -> void:
	var event := InputEventScreenTouch.new()
	event.index = finger
	event.position = at
	event.pressed = pressed
	get_viewport().push_input(event, true)


func _drag(finger: int, at: Vector2) -> void:
	var event := InputEventScreenDrag.new()
	event.index = finger
	event.position = at
	get_viewport().push_input(event, true)


func _make_joystick() -> TouchJoystick:
	var joystick := TouchJoystick.new()
	joystick.config = load("res://resources/touch_config.tres")
	add(joystick)
	return joystick


func _record_directions() -> Array[float]:
	var directions: Array[float] = []
	listen(Events.move_requested, func(direction: float) -> void: directions.append(direction))
	return directions


func test_joystick_appears_under_the_thumb_and_hides_on_release() -> void:
	var joystick := _make_joystick()
	assert_eq(joystick.visible, false)
	_touch(0, Vector2(100, 200), true)
	assert_eq(joystick.visible, true)
	assert_eq(joystick.position, Vector2(100, 200))
	_touch(0, Vector2(100, 200), false)
	assert_eq(joystick.visible, false)


func test_joystick_tilt_moves_at_full_speed_outside_the_dead_zone() -> void:
	_make_joystick()
	var directions := _record_directions()
	_touch(0, Vector2(100, 200), true)
	_drag(0, Vector2(105, 200))
	_drag(0, Vector2(120, 200))
	_drag(0, Vector2(200, 200))
	_drag(0, Vector2(70, 200))
	_touch(0, Vector2(70, 200), false)
	assert_eq(directions, [1.0, -1.0, 0.0] as Array[float])


func test_joystick_ignores_the_right_half_and_other_fingers() -> void:
	var joystick := _make_joystick()
	var directions := _record_directions()
	_touch(0, Vector2(500, 200), true)
	assert_eq(joystick.visible, false)
	_touch(1, Vector2(100, 200), true)
	_touch(2, Vector2(200, 200), true)
	_drag(2, Vector2(260, 200))
	_touch(2, Vector2(260, 200), false)
	assert_eq(joystick.position, Vector2(100, 200))
	assert_eq(joystick.visible, true)
	assert_eq(directions.size(), 0)


func test_controls_show_only_with_a_touchscreen() -> void:
	var emulating := Input.emulate_touch_from_mouse
	for touchscreen: bool in [false, true]:
		Input.emulate_touch_from_mouse = touchscreen
		var controls: TouchControls = add(TouchControls.new())
		assert_eq(controls.visible, touchscreen)
	Input.emulate_touch_from_mouse = emulating


func test_move_and_jump_together_in_the_main_scene() -> void:
	var emulating := Input.emulate_touch_from_mouse
	Input.emulate_touch_from_mouse = true
	var main: Node = add(load("res://src/main/main.tscn").instantiate())
	var player: Player = main.get_node("Player")
	await physics_frames(10)
	var start := player.position
	var button: Vector2 = load("res://resources/touch_config.tres").jump_button_center

	_touch(0, Vector2(100, 250), true)
	_drag(0, Vector2(150, 250))
	_touch(1, button, true)
	await physics_frames(10)
	_touch(1, button, false)
	_touch(0, Vector2(150, 250), false)

	assert_eq(player.position.x > start.x, true, "moved right")
	assert_eq(player.position.y < start.y - 20, true, "jumped")
	Input.emulate_touch_from_mouse = emulating
