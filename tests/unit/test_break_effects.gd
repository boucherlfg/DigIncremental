extends TestCase

var _dirt: BlockType = load("res://resources/blocks/dirt.tres")
var _config: EffectsConfig = load("res://resources/effects_config.tres")


func _make_burst() -> DebrisBurst:
	var burst := DebrisBurst.new()
	burst.config = _config
	add(burst)
	return burst


func _make_flight() -> PickupFlight:
	var flight := PickupFlight.new()
	flight.config = _config
	flight.ui = load("res://resources/carried_config.tres")
	add(flight)
	return flight


func test_a_broken_tile_is_announced_at_its_centre() -> void:
	var tiles := TileField.new()
	tiles.config = load("res://resources/level_config.tres")
	add(tiles)
	var broken: Array[Vector2] = []
	listen(Events.tile_broken, func(at: Vector2, _block: BlockType) -> void: broken.append(at))
	var at := tiles.to_global(tiles.map_to_local(Vector2i(3, 0)))
	for i in 4:
		Events.hit_requested.emit(at + Vector2(3, 2), 2.0)
	assert_eq(broken.size(), 0, "only damaged")
	Events.hit_requested.emit(at + Vector2(3, 2), 2.0)
	assert_eq(broken, [at] as Array[Vector2])


func test_a_block_with_no_room_left_for_it_does_not_fly() -> void:
	var tiles := TileField.new()
	tiles.config = load("res://resources/level_config.tres")
	add(tiles)
	var collected: Array[Vector2] = []
	listen(Events.block_collected, func(at: Vector2, _block: BlockType) -> void: collected.append(at))
	Events.inventory_changed.emit({}, 4, 5)
	var at := tiles.to_global(tiles.map_to_local(Vector2i(3, 0)))
	Events.hit_requested.emit(at, 10.0)
	assert_eq(collected, [at] as Array[Vector2])
	Events.inventory_changed.emit({}, 5, 5)
	Events.bomb_exploded.emit(at + Vector2(12, 0), 1.0, 10.0)
	assert_eq(tiles.has_tile(Vector2i(4, 0)), false)
	assert_eq(collected.size(), 1)


func test_chunks_burst_from_the_tile_then_disappear() -> void:
	var burst := _make_burst()
	Events.tile_broken.emit(Vector2(100, 100), _dirt)
	assert_eq(burst.get_child_count(), _config.debris_count)
	burst._process(0.1)
	var places := {}
	for chunk: Sprite2D in burst.get_children():
		assert_eq(chunk.position != Vector2(100, 100), true, "moved")
		places[chunk.position] = true
	assert_eq(places.size(), _config.debris_count, "spread out")
	burst._process(_config.debris_seconds)
	assert_eq(burst.get_child_count(), 0)


func test_the_block_flies_to_the_carried_blocks_then_disappears() -> void:
	var flight := _make_flight()
	var start := Vector2(300, 200)
	Events.block_collected.emit(get_viewport().get_canvas_transform().affine_inverse() * start, _dirt)
	var block: Sprite2D = flight.get_child(0)
	assert_eq(block.texture, _dirt.icon)
	assert_eq(block.position.is_equal_approx(start), true, "starts at the tile")
	flight._process(_config.flight_seconds * 0.5)
	var halfway := block.position.distance_to(flight.target())
	assert_eq(halfway < start.distance_to(flight.target()), true, "closer")
	flight._process(_config.flight_seconds * 0.49)
	assert_eq(block.position.distance_to(flight.target()) < 15.0, true, "nearly there")
	flight._process(_config.flight_seconds * 0.02)
	assert_eq(flight.get_child_count(), 0)


func test_the_target_is_the_first_carried_block() -> void:
	var main: Node = add(load("res://src/main/main.tscn").instantiate())
	var flight: PickupFlight = main.get_node("Hud/PickupFlight")
	await physics_frames(3)
	Events.block_mined.emit(_dirt)
	await get_tree().process_frame
	await get_tree().process_frame
	var icon: Control = main.get_node("Hud/Status/Carried").get_child(0).get_child(0)
	assert_eq(icon.get_global_rect().has_point(flight.target()), true, "%s in %s" % [flight.target(), icon.get_global_rect()])


func test_a_swing_that_leaves_a_tile_standing_chips_it() -> void:
	var tiles := TileField.new()
	tiles.config = load("res://resources/level_config.tres")
	add(tiles)
	var chipped: Array[Vector2] = []
	listen(Events.tile_chipped, func(at: Vector2, block: BlockType) -> void:
		assert_eq(block, _dirt)
		chipped.append(at))
	var at := tiles.to_global(tiles.map_to_local(Vector2i(3, 0))) + Vector2(3, 2)
	Events.hit_requested.emit(at, 2.0)
	assert_eq(chipped, [at] as Array[Vector2], "from the spot struck")
	Events.hit_requested.emit(at, 10.0)
	assert_eq(chipped.size(), 1, "the breaking swing bursts instead")


func test_chips_fly_up_from_the_spot_then_vanish() -> void:
	var burst := _make_burst()
	Events.tile_chipped.emit(Vector2(100, 100), _dirt)
	assert_eq(burst.get_child_count(), _config.chip_count)
	burst._process(0.05)
	for chip: Sprite2D in burst.get_children():
		assert_eq(chip.position.y < 100.0, true, "upward")
		assert_eq(chip.texture, _dirt.debris_texture)
		assert_eq(chip.scale, Vector2.ONE * _config.chip_scale)
	burst._process(_config.chip_seconds)
	assert_eq(burst.get_child_count(), 0)
