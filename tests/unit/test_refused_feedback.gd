extends TestCase

var _mining: MiningConfig = load("res://resources/mining_config.tres")


func test_a_full_inventory_refuses_swings_within_reach() -> void:
	var pickaxe := Pickaxe.new()
	pickaxe.config = _mining
	add(pickaxe)
	var refused: Array[Vector2] = []
	listen(Events.mine_refused, func(at: Vector2, _radius: float) -> void: refused.append(at))
	Events.player_moved.emit(Vector2.ZERO, true)
	Events.mine_requested.emit(Vector2(10, 0))
	assert_eq(refused.size(), 0, "room left")
	Events.inventory_changed.emit({}, 5, 5)
	Events.mine_requested.emit(Vector2(500, 0))
	Events.mine_requested.emit(Vector2(0, 10))
	assert_eq(refused, [Vector2(0, 10)] as Array[Vector2])


func test_the_tile_and_cursor_turn_red_then_recover() -> void:
	var main: Node = add(load("res://src/main/main.tscn").instantiate())
	var tiles: TileField = main.get_node("TileField")
	var flash: RefusedFlash = main.get_node("RefusedFlash")
	var cursor: MouseCursor = main.get_node("CursorLayer/MouseCursor")
	await physics_frames(2)
	var at := tiles.to_global(tiles.map_to_local(Vector2i(3, 0)))
	Events.mine_refused.emit(at, 0.0)
	assert_eq(flash.get_used_cells(), [Vector2i(3, 0)] as Array[Vector2i])
	assert_eq(cursor.modulate, _mining.refused_tint)
	await get_tree().create_timer(_mining.refused_seconds + 0.2).timeout
	assert_eq(flash.get_used_cells().size(), 0)
	assert_eq(cursor.modulate, Color.WHITE)


func test_refusing_empty_air_shows_nothing() -> void:
	var tiles := TileField.new()
	tiles.config = load("res://resources/level_config.tres")
	add(tiles)
	var reports: Array[int] = []
	listen(Events.cells_refused, func(cells: Array[Vector2i]) -> void: reports.append(cells.size()))
	Events.mine_refused.emit(Vector2(10, 10), 0.0)
	assert_eq(reports.size(), 0)
