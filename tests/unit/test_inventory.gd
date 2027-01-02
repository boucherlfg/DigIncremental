extends TestCase

var _dirt: BlockType = load("res://resources/blocks/dirt.tres")


func _make_inventory() -> Inventory:
	var inventory := Inventory.new()
	inventory.config = load("res://resources/inventory_config.tres")
	add(inventory)
	return inventory


func test_holds_five_blocks_and_no_more() -> void:
	var inventory := _make_inventory()
	for i in 7:
		Events.block_mined.emit(_dirt)
	assert_eq(inventory.count_of(_dirt), 5)
	assert_eq(inventory.used(), 5)


func test_selling_hands_over_one_block_at_a_time() -> void:
	var inventory := _make_inventory()
	var sales: Array[Dictionary] = []
	listen(Events.blocks_sold, func(sold: Dictionary) -> void: sales.append(sold))
	Events.sell_requested.emit(_dirt)
	assert_eq(sales.size(), 0, "nothing to sell")
	Events.block_mined.emit(_dirt)
	Events.block_mined.emit(_dirt)
	Events.sell_requested.emit(_dirt)
	assert_eq(sales.size(), 1)
	assert_eq(sales[0][_dirt], 1)
	assert_eq(inventory.used(), 1)
	Events.sell_requested.emit(_dirt)
	assert_eq(inventory.used(), 0)


func test_dirt_sells_for_one_dollar_a_block() -> void:
	var wallet: Wallet = add(Wallet.new())
	Events.blocks_sold.emit({_dirt: 5})
	Events.blocks_sold.emit({_dirt: 2})
	assert_eq(wallet.money, 7)


func test_a_broken_tile_drops_dirt() -> void:
	var tiles := TileField.new()
	tiles.config = load("res://resources/level_config.tres")
	add(tiles)
	var mined: Array[BlockType] = []
	listen(Events.block_mined, func(block: BlockType) -> void: mined.append(block))
	var at := tiles.to_global(tiles.map_to_local(Vector2i(3, 0)))
	for i in 4:
		Events.hit_requested.emit(at, 1.0)
	assert_eq(mined.size(), 0, "not yet")
	Events.hit_requested.emit(at, 1.0)
	assert_eq(mined, [_dirt] as Array[BlockType])
