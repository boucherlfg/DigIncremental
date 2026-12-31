extends TestCase


func _start() -> Node:
	var main: Node = add(load("res://src/main/main.tscn").instantiate())
	await physics_frames(10)
	return main


func _dig(main: Node, columns: Array) -> void:
	var tiles: TileField = main.get_node("TileField")
	for column: int in columns:
		Events.hit_requested.emit(tiles.to_global(tiles.map_to_local(Vector2i(column, 0))), 100.0, 0.0)
	await physics_frames(30)


func test_the_seller_stays_while_something_is_under_him() -> void:
	var main := await _start()
	var seller: Seller = main.get_node("SellerBody/Seller")
	# He stands across columns 79 and 80; one of them is enough.
	await _dig(main, [79])
	assert_eq(seller.global_position.distance_to(Vector2(960, 304)) < 0.5, true, str(seller.global_position))


func test_the_seller_drops_when_nothing_is_under_him() -> void:
	var main := await _start()
	var seller: Seller = main.get_node("SellerBody/Seller")
	await _dig(main, [79, 80])
	assert_eq(absf(seller.global_position.y - 316.0) < 0.5, true, str(seller.global_position))


func test_the_player_does_not_hold_him_up() -> void:
	var main := await _start()
	var player: Player = main.get_node("Player")
	var body: FallingBody = main.get_node("SellerBody")
	assert_eq(body.collision_mask & player.collision_layer, 0)
