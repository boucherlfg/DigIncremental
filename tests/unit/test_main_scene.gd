extends TestCase
## End to end: real key presses move the player in the shipped scene.


func _key(keycode: Key, pressed: bool) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = keycode
	event.pressed = pressed
	Input.parse_input_event(event)
	Input.flush_buffered_events()


func test_keys_move_and_jump() -> void:
	var main: Node = add(load("res://src/main/main.tscn").instantiate())
	var player: Player = main.get_node("Player")
	await physics_frames(10)
	var start := player.position

	_key(KEY_RIGHT, true)
	await physics_frames(10)
	_key(KEY_RIGHT, false)
	assert_eq(player.position.x > start.x, true, "moved right")

	_key(KEY_SPACE, true)
	await physics_frames(10)
	_key(KEY_SPACE, false)
	assert_eq(player.position.y < start.y - 20, true, "jumped")


func test_camera_follows_the_miner() -> void:
	var main: Node = add(load("res://src/main/main.tscn").instantiate())
	var player: Player = main.get_node("Player")
	var camera: Camera2D = main.get_node("Player/Camera")
	await physics_frames(2)
	player.position.x += 500
	await physics_frames(2)
	await get_tree().process_frame
	assert_eq(camera.is_current(), true)
	assert_eq(camera.get_screen_center_position(), player.global_position)


func test_clicking_the_tile_underfoot_mines_it() -> void:
	var main: Node = add(load("res://src/main/main.tscn").instantiate())
	var tiles: TileField = main.get_node("TileField")
	var player: Player = main.get_node("Player")
	await physics_frames(10)
	await get_tree().process_frame
	var cell := tiles.local_to_map(tiles.to_local(player.position + Vector2(6, 22)))
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = true
	event.position = get_viewport().get_canvas_transform() * tiles.to_global(tiles.map_to_local(cell))
	for i in 5:
		assert_eq(tiles.has_tile(cell), true, "before hit %d" % (i + 1))
		get_viewport().push_input(event, true)
		await physics_frames(65)
	assert_eq(tiles.has_tile(cell), false)
