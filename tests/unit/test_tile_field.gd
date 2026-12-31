extends TestCase


func _make_tiles() -> TileField:
	var tiles := TileField.new()
	tiles.config = load("res://resources/level_config.tres")
	add(tiles)
	return tiles


func test_tiles_are_square_and_half_as_wide_as_the_player() -> void:
	var tiles := _make_tiles()
	var player: PlayerConfig = load("res://resources/player_config.tres")
	assert_eq(float(tiles.tile_set.tile_size.x), player.size.x / 2)
	assert_eq(tiles.tile_set.tile_size.y, tiles.tile_set.tile_size.x)


func test_floor_is_three_screens_wide_and_twenty_tiles_deep() -> void:
	var tiles := _make_tiles()
	var screen: int = ProjectSettings.get_setting("display/window/size/viewport_width")
	assert_eq(tiles.get_used_rect().size, Vector2i(screen * 3 / tiles.config.tile_size, 20))
	assert_eq(tiles.get_used_cells().size(), 160 * 20)


func test_a_tile_breaks_on_the_fifth_hit_only_itself() -> void:
	var tiles := _make_tiles()
	var at := tiles.to_global(tiles.map_to_local(Vector2i(3, 0)))
	for i in 4:
		Events.hit_requested.emit(at)
	assert_eq(tiles.has_tile(Vector2i(3, 0)), true, "after four")
	Events.hit_requested.emit(at)
	assert_eq(tiles.has_tile(Vector2i(3, 0)), false, "after five")
	assert_eq(tiles.has_tile(Vector2i(4, 0)), true, "neighbour")


func test_hitting_empty_air_reports_nothing() -> void:
	_make_tiles()
	var cells: Array[Vector2i] = []
	listen(Events.tile_hit, func(cell: Vector2i) -> void: cells.append(cell))
	Events.hit_requested.emit(Vector2(10, 10))
	assert_eq(cells.size(), 0)
