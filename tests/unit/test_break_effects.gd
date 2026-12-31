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
	flight.ui = load("res://resources/inventory_ui_config.tres")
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
		Events.hit_requested.emit(at + Vector2(3, 2), 1.0, 0.0)
	assert_eq(broken.size(), 0, "only damaged")
	Events.hit_requested.emit(at + Vector2(3, 2), 1.0, 0.0)
	assert_eq(broken, [at] as Array[Vector2])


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


func test_the_block_flies_to_the_inventory_button_then_disappears() -> void:
	var flight := _make_flight()
	var start := Vector2(300, 200)
	Events.tile_broken.emit(get_viewport().get_canvas_transform().affine_inverse() * start, _dirt)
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


func test_the_target_is_the_inventory_button() -> void:
	var flight := _make_flight()
	var button := InventoryButton.new()
	button.config = flight.ui
	add(button)
	assert_eq(flight.target(), button.get_rect().get_center())
