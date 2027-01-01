extends TestCase


func _make_tiles() -> TileField:
	var tiles := TileField.new()
	tiles.config = load("res://resources/level_config.tres")
	add(tiles)
	return tiles


func test_tiles_are_square() -> void:
	assert_eq(_make_tiles().tile_set.tile_size, Vector2i(12, 12))


func test_floor_is_three_screens_wide_and_two_thousand_tiles_deep() -> void:
	var tiles := _make_tiles()
	var screen: int = ProjectSettings.get_setting("display/window/size/viewport_width")
	assert_eq(tiles.config.columns, screen * 3 / tiles.config.tile_size)
	assert_eq(tiles.config.rows, 2000)
	assert_eq(tiles.get_used_rect().size, Vector2i(160, tiles.config.rows_ahead), "laid at first")


func test_more_rows_are_laid_on_the_way_down_to_the_bottom() -> void:
	var tiles := _make_tiles()
	var hole := Vector2i(3, 0)
	tiles.erase_cell(hole)
	Events.player_moved.emit(_tile_point(tiles, 3.5, 500.5), true)
	assert_eq(tiles.has_tile(Vector2i(3, 500 + tiles.config.rows_ahead - 1)), true, "ahead")
	assert_eq(tiles.has_tile(hole), false, "a dug hole stays")
	Events.player_moved.emit(_tile_point(tiles, 3.5, 1999.5), true)
	assert_eq(tiles.has_tile(Vector2i(0, 1999)), true, "the last row")
	assert_eq(tiles.has_tile(Vector2i(0, 2000)), false, "and no further")


func test_a_tile_breaks_on_the_fifth_hit_only_itself() -> void:
	var tiles := _make_tiles()
	var at := tiles.to_global(tiles.map_to_local(Vector2i(3, 0)))
	for i in 4:
		Events.hit_requested.emit(at, 1.0)
	assert_eq(tiles.has_tile(Vector2i(3, 0)), true, "after four")
	Events.hit_requested.emit(at, 1.0)
	assert_eq(tiles.has_tile(Vector2i(3, 0)), false, "after five")
	assert_eq(tiles.has_tile(Vector2i(4, 0)), true, "neighbour")


func test_hitting_empty_air_reports_nothing() -> void:
	_make_tiles()
	var cells: Array[Vector2i] = []
	listen(Events.tile_damaged, func(cell: Vector2i, _damage: float) -> void: cells.append(cell))
	listen(Events.hit_landed, func(_at: Vector2) -> void: cells.append(Vector2i.ZERO))
	Events.hit_requested.emit(Vector2(10, 10), 1.0)
	assert_eq(cells.size(), 0)


## A point of the floor, in global coordinates, from coordinates measured in tiles.
func _tile_point(tiles: TileField, x: float, y: float) -> Vector2:
	return tiles.to_global(Vector2(x, y) * tiles.config.tile_size)


func test_any_tile_can_be_hit_even_one_that_is_buried() -> void:
	var tiles := _make_tiles()
	var hit: Array[Vector2i] = []
	listen(Events.tile_damaged, func(cell: Vector2i, _damage: float) -> void: hit.append(cell))
	Events.hit_requested.emit(_tile_point(tiles, 3.5, 3.5), 1.0)
	assert_eq(hit, [Vector2i(3, 3)] as Array[Vector2i])


func test_the_ray_works_in_every_direction() -> void:
	var tiles := _make_tiles()
	# A hollow around cell (10, 5), so that each ray has to cross empty tiles.
	for x in range(8, 13):
		for y in range(3, 8):
			tiles.erase_cell(Vector2i(x, y))
	var centre := _tile_point(tiles, 10.5, 5.5)
	var expected := {
		Vector2(0, -5): Vector2i(10, 2), Vector2(0, 5): Vector2i(10, 8),
		Vector2(-5, 0): Vector2i(7, 5), Vector2(5, 0): Vector2i(13, 5),
		Vector2(5, 4): Vector2i(13, 7), Vector2(-4, -5): Vector2i(8, 2),
	}
	for way: Vector2 in expected:
		var found := tiles.first_tile_on_ray(centre, centre + way * tiles.config.tile_size)
		assert_eq(found.is_empty(), false, str(way))
		if not found.is_empty():
			assert_eq(found[0], expected[way], str(way))


func test_the_ray_reports_where_it_enters_and_stops_at_its_end() -> void:
	var tiles := _make_tiles()
	var from := _tile_point(tiles, 3.5, -2)
	assert_eq(tiles.first_tile_on_ray(from, _tile_point(tiles, 3.5, -0.1)), [], "short")
	var found := tiles.first_tile_on_ray(from, _tile_point(tiles, 3.5, 1))
	assert_eq((found[1] as Vector2).is_equal_approx(_tile_point(tiles, 3.5, 0)), true, str(found[1]))


func test_floor_has_no_outlines() -> void:
	var image: Image = (load("res://resources/blocks/dirt.tres") as BlockType).tile_texture.get_image()
	var base := image.get_pixel(0, 0)
	for x in range(0, image.get_width(), 12):
		var same := 0
		for y in image.get_height():
			if image.get_pixel(x, y) == base:
				same += 1
		assert_eq(same > image.get_height() / 2, true, "a line along column %d" % x)


func test_a_damaged_tile_recovers_one_hit_every_five_seconds() -> void:
	var tiles := _make_tiles()
	var cell := Vector2i(3, 0)
	var at := tiles.to_global(tiles.map_to_local(cell))
	var damage: Array[int] = []
	# In whole hits: dirt takes five.
	listen(Events.tile_damaged, func(_cell: Vector2i, part: float) -> void: damage.append(roundi(part * 5)))
	Events.hit_requested.emit(at, 1.0)
	Events.hit_requested.emit(at, 1.0)
	tiles._physics_process(4.9)
	assert_eq(damage, [1, 2] as Array[int], "not yet")
	tiles._physics_process(0.2)
	assert_eq(damage, [1, 2, 1] as Array[int], "one back")
	tiles._physics_process(5.0)
	tiles._physics_process(20.0)
	assert_eq(damage, [1, 2, 1, 0] as Array[int], "whole, and no further")


func test_a_new_hit_restarts_the_healing_timer() -> void:
	var tiles := _make_tiles()
	var at := tiles.to_global(tiles.map_to_local(Vector2i(3, 0)))
	var damage: Array[int] = []
	# In whole hits: dirt takes five.
	listen(Events.tile_damaged, func(_cell: Vector2i, part: float) -> void: damage.append(roundi(part * 5)))
	Events.hit_requested.emit(at, 1.0)
	tiles._physics_process(4.0)
	Events.hit_requested.emit(at, 1.0)
	tiles._physics_process(4.0)
	assert_eq(damage, [1, 2] as Array[int])
