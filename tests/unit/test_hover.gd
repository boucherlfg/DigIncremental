extends TestCase


func _move_mouse(at: Vector2, device: int = 0) -> void:
	var event := InputEventMouseMotion.new()
	event.position = at
	event.device = device
	get_viewport().push_input(event, true)


func test_reports_the_mouse_but_not_touches_or_a_mouse_that_left() -> void:
	var hover: HoverInput = add(HoverInput.new())
	var aims: Array[Vector2] = []
	listen(Events.aim_changed, func(at: Vector2) -> void: aims.append(at))
	_move_mouse(Vector2(50, 60), InputEvent.DEVICE_ID_EMULATION)
	await physics_frames(2)
	assert_eq(aims.back(), Vector2.INF, "touch")
	_move_mouse(Vector2(30, 40))
	await physics_frames(2)
	assert_eq(aims.back(), Vector2(30, 40))
	hover.notification(NOTIFICATION_WM_MOUSE_EXIT)
	await physics_frames(2)
	assert_eq(aims.back(), Vector2.INF, "left")


func test_shades_only_the_tile_a_click_would_hit() -> void:
	var main: Node = add(load("res://src/main/main.tscn").instantiate())
	var tiles: TileField = main.get_node("TileField")
	var shade: TargetHighlight = main.get_node("TargetHighlight")
	var player: Player = main.get_node("Player")
	await physics_frames(10)
	var below := tiles.local_to_map(tiles.to_local(player.position + Vector2(0, 17)))
	# Pointing far below, past the reach and behind other tiles.
	Events.aim_changed.emit(player.position + Vector2(0, 300))
	assert_eq(shade.get_used_cells(), [below] as Array[Vector2i])
	# Pointing at the air between the character and the floor still finds the tile beyond.
	Events.aim_changed.emit(player.position + Vector2(0, 2))
	assert_eq(shade.get_used_cells(), [below] as Array[Vector2i])
	Events.aim_changed.emit(player.position + Vector2(0, -30))
	assert_eq(shade.get_used_cells().size(), 0, "nothing that way")
	Events.aim_changed.emit(player.position + Vector2(0, 30))
	Events.aim_changed.emit(Vector2.INF)
	assert_eq(shade.get_used_cells().size(), 0, "nowhere")
