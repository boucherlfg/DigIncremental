extends TestCase

var _dirt: BlockType = load("res://resources/blocks/dirt.tres")


## With auto-selling bought, unless asked otherwise.
func _start(automatic: bool = true) -> Array:
	var inventory := Inventory.new()
	inventory.config = load("res://resources/inventory_config.tres")
	add(inventory)
	var wallet: Wallet = add(Wallet.new())
	var seller := AutoSeller.new()
	seller.config = load("res://resources/sale_config.tres")
	add(seller)
	# Time is stepped by hand below.
	seller.set_process(false)
	if automatic:
		Events.skill_changed.emit(load("res://resources/skills/auto_sell.tres"), true)
	return [inventory, wallet, seller]


func test_sells_one_block_every_ten_seconds() -> void:
	var parts := _start()
	var inventory: Inventory = parts[0]
	var wallet: Wallet = parts[1]
	var seller: AutoSeller = parts[2]
	for i in 3:
		Events.block_mined.emit(_dirt)
	seller._process(9.9)
	assert_eq(inventory.used(), 3, "not yet")
	seller._process(0.2)
	assert_eq(inventory.used(), 2)
	assert_eq(wallet.money, 1)
	seller._process(10.0)
	seller._process(10.0)
	assert_eq(inventory.used(), 0)
	assert_eq(wallet.money, 3)


func test_time_with_an_empty_bag_does_not_count() -> void:
	var parts := _start()
	var inventory: Inventory = parts[0]
	var seller: AutoSeller = parts[2]
	seller._process(10.0)
	Events.block_mined.emit(_dirt)
	seller._process(9.5)
	assert_eq(inventory.used(), 1)


func test_the_shipped_scene_sells_on_its_own() -> void:
	var main: Node = add(load("res://src/main/main.tscn").instantiate())
	await physics_frames(2)
	Events.skill_changed.emit(load("res://resources/skills/auto_sell.tres"), true)
	Events.block_mined.emit(_dirt)
	await get_tree().create_timer(10.3).timeout
	assert_eq((main.get_node("Inventory") as Inventory).used(), 0)
	assert_eq((main.get_node("Wallet") as Wallet).money, 1)


func test_each_selling_upgrade_takes_two_seconds_off() -> void:
	var parts := _start()
	var inventory: Inventory = parts[0]
	var seller: AutoSeller = parts[2]
	Events.skill_changed.emit(load("res://resources/skills/sell_speed.tres"), true)
	assert_eq(seller.seconds_for(_dirt), 8.0)
	for i in 3:
		Events.block_mined.emit(_dirt)
	seller._process(8.1)
	assert_eq(inventory.used(), 2)
	for id: String in ["sell_speed_2", "sell_speed_3"]:
		Events.skill_changed.emit(load("res://resources/skills/%s.tres" % id), true)
	assert_eq(seller.seconds_for(_dirt), 4.0)
	seller._process(8.1)
	assert_eq(inventory.used(), 0)


func test_without_the_upgrade_blocks_sell_only_by_clicking_ten_times() -> void:
	var parts := _start(false)
	var inventory: Inventory = parts[0]
	var seller: AutoSeller = parts[2]
	Events.sale_boost_requested.emit(_dirt)
	Events.block_mined.emit(_dirt)
	seller._process(100.0)
	assert_eq(inventory.used(), 1, "nothing on its own")
	for i in 9:
		Events.sale_boost_requested.emit(_dirt)
	assert_eq(inventory.used(), 1, "one click short, and none counted with an empty bag")
	Events.sale_boost_requested.emit(_dirt)
	assert_eq(inventory.used(), 0)
	for id: String in ["click_boost", "click_boost_2"]:
		Events.skill_changed.emit(load("res://resources/skills/%s.tres" % id), true)
	assert_eq(seller.click_seconds(), 2.0)


func test_auto_selling_is_a_milestone_after_the_click_upgrade() -> void:
	var skill: SkillData = load("res://resources/skills/auto_sell.tres")
	assert_eq([skill.parent, skill.price, skill.milestone], [&"click_boost", 90, true])


func test_higher_tiers_take_longer_to_sell() -> void:
	var parts := _start()
	var inventory: Inventory = parts[0]
	var seller: AutoSeller = parts[2]
	var times: Array[float] = []
	for id: String in ["dirt", "stone", "iron", "gold", "crystal", "obsidian"]:
		times.append(seller.seconds_for(load("res://resources/blocks/%s.tres" % id)))
	assert_eq(times, [10.0, 50.0, 250.0, 1250.0, 6250.0, 31250.0] as Array[float])
	for i in range(1, 6):
		assert_eq(times[i], times[i - 1] * 5.0, "five times the one before")
	# Dirt goes first, and then the stone behind it needs five times as long.
	Events.block_mined.emit(_dirt)
	Events.block_mined.emit(load("res://resources/blocks/stone.tres"))
	seller._process(10.0)
	assert_eq(inventory.used(), 1)
	seller._process(49.9)
	assert_eq(inventory.used(), 1, "not yet")
	seller._process(0.1)
	assert_eq(inventory.used(), 0)


func test_clicking_any_kind_sells_that_kind() -> void:
	var parts := _start(false)
	var inventory: Inventory = parts[0]
	var wallet: Wallet = parts[1]
	var stone: BlockType = load("res://resources/blocks/stone.tres")
	Events.block_mined.emit(_dirt)
	Events.block_mined.emit(stone)
	for i in 49:
		Events.sale_boost_requested.emit(stone)
	assert_eq(inventory.count_of(stone), 1, "one click short")
	Events.sale_boost_requested.emit(stone)
	assert_eq(inventory.count_of(stone), 0)
	assert_eq(inventory.count_of(_dirt), 1, "the first line is left alone")
	assert_eq(wallet.money, 5)


func test_each_kind_keeps_its_own_progress() -> void:
	var parts := _start(false)
	var inventory: Inventory = parts[0]
	var stone: BlockType = load("res://resources/blocks/stone.tres")
	Events.block_mined.emit(_dirt)
	Events.block_mined.emit(stone)
	for i in 9:
		Events.sale_boost_requested.emit(_dirt)
	Events.sale_boost_requested.emit(stone)
	assert_eq(inventory.used(), 2)
	Events.sale_boost_requested.emit(_dirt)
	assert_eq(inventory.count_of(_dirt), 0, "the stone click did not reset it")
