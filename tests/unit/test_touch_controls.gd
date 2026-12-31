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


func test_joystick_stays_bottom_left_and_recenters_on_release() -> void:
	var joystick := _make_joystick()
	var center := joystick.position
	var knob: Sprite2D = joystick.get_child(1)
	assert_eq(joystick.visible, true)
	_touch(0, center + Vector2(30, 0), true)
	assert_eq(joystick.position, center)
	assert_eq(knob.position, Vector2(30, 0))
	_touch(0, center, false)
	assert_eq(knob.position, Vector2.ZERO)


func test_joystick_tilt_moves_at_full_speed_outside_the_dead_zone() -> void:
	var center := _make_joystick().position
	var directions := _record_directions()
	_touch(0, center, true)
	_drag(0, center + Vector2(5, 0))
	_drag(0, center + Vector2(20, 0))
	_drag(0, center + Vector2(100, 0))
	_drag(0, center + Vector2(-30, 0))
	_touch(0, center, false)
	assert_eq(directions, [1.0, -1.0, 0.0] as Array[float])


func test_joystick_only_takes_one_thumb_that_lands_on_it() -> void:
	var joystick := _make_joystick()
	var center := joystick.position
	var directions := _record_directions()
	_touch(0, center + Vector2(joystick.config.joystick_radius + 2, 0), true)
	_drag(0, center + Vector2(90, 0))
	assert_eq(directions.size(), 0, "landed outside")
	_touch(1, center, true)
	_touch(2, center + Vector2(40, 0), true)
	_drag(2, center + Vector2(-40, 0))
	_touch(2, center, false)
	assert_eq(directions.size(), 0, "second thumb")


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
	var jump: JumpButton = main.get_node("TouchControls/JumpButton")
	var button := jump.position + jump.config.jump_button.get_size() / 2

	var stick: Vector2 = main.get_node("TouchControls/Joystick").position
	_touch(0, stick, true)
	_drag(0, stick + Vector2(50, 0))
	_touch(1, button, true)
	await physics_frames(10)
	_touch(1, button, false)
	_touch(0, stick + Vector2(50, 0), false)

	assert_eq(player.position.x > start.x, true, "moved right")
	assert_eq(player.position.y < start.y - 20, true, "jumped")
	Input.emulate_touch_from_mouse = emulating


func test_controls_stick_to_the_bottom_corners_of_any_screen() -> void:
	var screen := SubViewport.new()
	screen.size = Vector2i(640, 360)
	add(screen)
	var config: TouchConfig = load("res://resources/touch_config.tres")
	var joystick := TouchJoystick.new()
	joystick.config = config
	screen.add_child(joystick)
	var jump := JumpButton.new()
	jump.config = config
	screen.add_child(jump)
	for size: Vector2i in [Vector2i(640, 360), Vector2i(800, 360), Vector2i(640, 480)]:
		screen.size = size
		var button := jump.position + config.jump_button.get_size() / 2
		assert_eq(joystick.position, Vector2(64, size.y - 72), str(size))
		assert_eq(button, Vector2(size.x - 64, size.y - 72), str(size))
