extends TestCase


func _make_player_on_floor() -> Player:
	var level := Level.new()
	level.config = load("res://resources/level_config.tres")
	add(level)
	var tiles := TileField.new()
	tiles.config = level.config
	add(tiles)
	var player := Player.new()
	player.config = load("res://resources/player_config.tres")
	add(player)
	await physics_frames(10)
	return player


func test_rests_on_the_floor() -> void:
	var player: Player = await _make_player_on_floor()
	assert_eq(player.is_on_floor(), true)


func test_moves_both_ways_and_stops() -> void:
	var player: Player = await _make_player_on_floor()
	var start := player.position.x
	Events.move_requested.emit(1.0)
	await physics_frames(10)
	var right := player.position.x
	assert_eq(right > start, true, "right")
	Events.move_requested.emit(-1.0)
	await physics_frames(10)
	assert_eq(player.position.x < right, true, "left")
	Events.move_requested.emit(0.0)
	await physics_frames(2)
	var stopped := player.position.x
	await physics_frames(5)
	assert_eq(player.position.x, stopped, "stop")


func test_jumps_three_blocks_high_and_lands() -> void:
	var player: Player = await _make_player_on_floor()
	var ground := player.position.y
	Events.jump_requested.emit()
	var highest := ground
	for frame in 90:
		await physics_frames(1)
		highest = minf(highest, player.position.y)
	var tile: int = load("res://resources/level_config.tres").tile_size
	var height := ground - highest
	assert_eq(height >= 3 * tile and height < 4 * tile, true, "rose %s" % height)
	assert_eq(player.is_on_floor(), true, "landed")


func test_cannot_jump_in_mid_air() -> void:
	var player: Player = await _make_player_on_floor()
	Events.jump_requested.emit()
	await physics_frames(10)
	var falling_speed := player.velocity.y
	Events.jump_requested.emit()
	await physics_frames(2)
	assert_eq(player.velocity.y > falling_speed, true)


func test_stays_between_the_ends_of_the_floor() -> void:
	var player: Player = await _make_player_on_floor()
	var floor_rect: Rect2 = load("res://resources/level_config.tres").floor_rect()
	var half := player.config.size.x / 2
	Events.move_requested.emit(-1.0)
	await physics_frames(150)
	assert_eq(player.position.x >= floor_rect.position.x + half - 1, true, "left end")
	player.position.x = floor_rect.end.x - 60
	Events.move_requested.emit(1.0)
	await physics_frames(60)
	assert_eq(player.position.x <= floor_rect.end.x - half + 1, true, "right end")


## Leaves the character at the bottom of a pit this many tiles deep, around where
## it starts, and walks it to the right.
func _walk_out_of_a_pit(depth: int) -> Player:
	var player: Player = await _make_player_on_floor()
	var tiles: TileField = get_child(1)
	for x in range(72, 80):
		for y in depth:
			tiles.erase_cell(Vector2i(x, y))
	await physics_frames(30)
	Events.move_requested.emit(1.0)
	await physics_frames(30)
	return player


func test_walks_up_a_step_one_block_high() -> void:
	var player: Player = await _walk_out_of_a_pit(1)
	var ground: float = player.config.spawn_position.y
	assert_eq(player.position.x > 80 * 12, true, "past the step: %s" % player.position)
	assert_eq(absf(player.position.y - ground) < 0.5, true, "back on the surface: %s" % player.position)


func test_does_not_walk_up_two_blocks() -> void:
	var player: Player = await _walk_out_of_a_pit(2)
	var ground: float = player.config.spawn_position.y
	assert_eq(player.position.x < 80 * 12, true, "stopped: %s" % player.position)
	assert_eq(absf(player.position.y - ground - 24.0) < 0.5, true, "still at the bottom: %s" % player.position)
