extends TestCase
## Trading with the seller, in the shipped scene.

var _main: Node
var _player: Player
var _seller: Seller
var _inventory: Inventory
var _menu: ShopMenu
var _dirt: BlockType = load("res://resources/blocks/dirt.tres")


## Stands the character this far to the left of the seller.
func _start(distance: float) -> void:
	_main = add(load("res://src/main/main.tscn").instantiate())
	_player = _main.get_node("Player")
	_seller = _main.get_node("SellerBody/Seller")
	_inventory = _main.get_node("Inventory")
	_menu = _main.get_node("Hud/ShopMenu")
	_player.position = _seller.global_position - Vector2(distance, 0)
	await physics_frames(5)


func test_stands_on_the_floor_in_the_middle_of_the_level() -> void:
	await _start(30)
	assert_eq(_seller.global_position, Vector2(960, 304))


func test_clicking_him_in_range_opens_his_menu() -> void:
	await _start(40)
	assert_eq(_menu.visible, false)
	Events.mine_requested.emit(_seller.global_position)
	assert_eq(_menu.visible, true)


func test_cannot_reach_him_out_of_range_or_when_pointing_elsewhere() -> void:
	await _start(120)
	Events.block_mined.emit(_dirt)
	Events.mine_requested.emit(_seller.global_position)
	assert_eq(_menu.visible, false, "too far")
	_player.position = _seller.global_position - Vector2(40, 0)
	await physics_frames(2)
	Events.mine_requested.emit(_player.position + Vector2(-20, 0))
	assert_eq(_menu.visible, false, "other way")


func test_a_tile_in_the_way_keeps_his_menu_shut() -> void:
	await _start(30)
	Events.block_mined.emit(_dirt)
	var tiles: TileField = _main.get_node("TileField")
	_player.set_physics_process(false)
	# Down in the floor, beside the seller, with tiles between them.
	_player.position = _seller.global_position + Vector2(-20, 30)
	Events.player_moved.emit(_player.position, true)
	Events.mine_requested.emit(_seller.global_position)
	assert_eq(_menu.visible, false)
	assert_eq(tiles.has_tile(tiles.local_to_map(tiles.to_local(Vector2(950, 330)))), true)


func test_clicking_him_does_not_mine_behind_him() -> void:
	await _start(30)
	var swings: Array[bool] = []
	listen(Events.hit_requested, func(_at: Vector2, _damage: float) -> void: swings.append(true))
	var targets: Array[Vector2] = []
	listen(Events.target_requested, func(at: Vector2) -> void: targets.append(at))
	var low := _seller.global_position + Vector2(0, 12)
	Events.mine_requested.emit(low)
	Events.aim_changed.emit(low)
	assert_eq(swings.size(), 0)
	assert_eq(targets.back(), Vector2.INF, "no shading")


func test_a_full_inventory_stops_mining_until_a_block_sells() -> void:
	await _start(40)
	for i in 5:
		Events.block_mined.emit(_dirt)
	var swings: Array[bool] = []
	listen(Events.hit_requested, func(_at: Vector2, _damage: float) -> void: swings.append(true))
	var cells: Array[Vector2i] = []
	listen(Events.cells_targeted, func(found: Array[Vector2i]) -> void: cells = found)
	var below := _player.position + Vector2(0, 40)
	Events.mine_requested.emit(below)
	Events.aim_changed.emit(below)
	assert_eq(swings.size(), 0, "no swing")
	assert_eq(cells.size(), 0, "no shading")
	Events.sell_requested.emit(load("res://resources/blocks/dirt.tres"))
	assert_eq(_inventory.used(), 4, "sold one")
	Events.mine_requested.emit(below)
	assert_eq(swings.size(), 1, "mining again")


func test_touching_the_joystick_or_a_button_does_not_mine() -> void:
	var emulating := Input.emulate_touch_from_mouse
	Input.emulate_touch_from_mouse = true
	await _start(400)
	await get_tree().process_frame
	var requests: Array[Vector2] = []
	listen(Events.mine_requested, func(at: Vector2) -> void: requests.append(at))
	var stick: Vector2 = _main.get_node("TouchControls/Joystick").position
	var full: Control = _main.get_node("Hud/FullscreenButton")
	var spots: Array[Vector2] = [stick, full.get_rect().get_center()]
	for i in spots.size():
		var touch := InputEventScreenTouch.new()
		touch.index = i
		touch.position = spots[i]
		touch.pressed = true
		get_viewport().push_input(touch, true)
		await physics_frames(3)
		touch.pressed = false
		get_viewport().push_input(touch, true)
		assert_eq(requests.size(), 0, "spot %d" % i)
	Input.emulate_touch_from_mouse = emulating


func test_clicking_a_tile_beyond_him_mines_it_instead() -> void:
	await _start(20)
	Events.block_mined.emit(_dirt)
	var swings: Array[Vector2] = []
	listen(Events.hit_requested, func(at: Vector2, _damage: float) -> void: swings.append(at))
	# On the floor, on a line from the character that passes through the seller.
	var beyond := _player.position + Vector2(36, 20)
	Events.mine_requested.emit(beyond)
	assert_eq(swings, [beyond] as Array[Vector2])
	assert_eq(_inventory.used(), 1)


func test_the_menu_closes_with_its_button_or_by_walking_away() -> void:
	await _start(40)
	Events.mine_requested.emit(_seller.global_position)
	_menu.close_button.pressed.emit()
	assert_eq(_menu.visible, false, "button")
	Events.mine_requested.emit(_seller.global_position)
	_player.position.x -= 100
	await physics_frames(3)
	assert_eq(_menu.visible, false, "walked away")


func test_the_character_appears_next_to_him_within_reach() -> void:
	var main: Node = add(load("res://src/main/main.tscn").instantiate())
	await physics_frames(5)
	var player: Player = main.get_node("Player")
	var seller: Seller = main.get_node("SellerBody/Seller")
	assert_eq(seller.global_position.x - player.position.x, 42.0)
	Events.mine_requested.emit(seller.global_position)
	assert_eq((main.get_node("Hud/ShopMenu") as ShopMenu).visible, true)


func test_the_second_range_upgrade_also_lets_him_be_reached_from_farther() -> void:
	await _start(40)
	Events.skill_changed.emit(load("res://resources/skills/reach_2.tres"), true)
	_player.set_physics_process(false)
	Events.mine_requested.emit(_seller.global_position)
	_player.position = _seller.global_position - Vector2(75, 0)
	Events.player_moved.emit(_player.position, true)
	assert_eq(_menu.visible, true, "still within reach")
