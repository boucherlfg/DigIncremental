extends TestCase


func after_input() -> void:
	await physics_frames(2)


func test_actions_become_movement_events() -> void:
	add(PlayerInput.new())
	var directions: Array[float] = []
	listen(Events.move_requested, func(direction: float) -> void: directions.append(direction))
	Input.action_press("move_left")
	await after_input()
	Input.action_release("move_left")
	await after_input()
	Input.action_press("move_right")
	await after_input()
	Input.action_release("move_right")
	await after_input()
	assert_eq(directions, [-1.0, 0.0, 1.0, 0.0] as Array[float])


func test_jump_is_requested_once_per_press() -> void:
	add(PlayerInput.new())
	var jumps: Array[bool] = []
	listen(Events.jump_requested, func() -> void: jumps.append(true))
	Input.action_press("jump")
	await physics_frames(5)
	Input.action_release("jump")
	await after_input()
	assert_eq(jumps.size(), 1)


func test_every_action_has_keys() -> void:
	for action in ["move_left", "move_right", "jump"]:
		assert_eq(InputMap.action_get_events(action).is_empty(), false, action)
