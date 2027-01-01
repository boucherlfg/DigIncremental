extends TestCase

var _dirt: BlockType = load("res://resources/blocks/dirt.tres")


func _start() -> Array:
	var inventory := Inventory.new()
	inventory.config = load("res://resources/inventory_config.tres")
	add(inventory)
	var wallet: Wallet = add(Wallet.new())
	var seller := AutoSeller.new()
	seller.config = load("res://resources/sale_config.tres")
	add(seller)
	# Time is stepped by hand below.
	seller.set_process(false)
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
	Events.block_mined.emit(_dirt)
	await get_tree().create_timer(10.3).timeout
	assert_eq((main.get_node("Inventory") as Inventory).used(), 0)
	assert_eq((main.get_node("Wallet") as Wallet).money, 1)


func test_each_level_of_the_upgrade_takes_a_second_off() -> void:
	var parts := _start()
	var inventory: Inventory = parts[0]
	var seller: AutoSeller = parts[2]
	var skill: SkillData = load("res://resources/skills/sell_speed.tres")
	assert_eq(skill.parent, &"stone")
	Events.skill_changed.emit(skill, 2)
	assert_eq(seller.seconds_per_block(), 8.0)
	for i in 3:
		Events.block_mined.emit(_dirt)
	seller._process(8.1)
	assert_eq(inventory.used(), 2)
	Events.skill_changed.emit(skill, 5)
	assert_eq(seller.seconds_per_block(), 5.0, "half the time")
	seller._process(10.1)
	assert_eq(inventory.used(), 0)


func test_a_click_takes_half_a_second_off_and_the_upgrade_adds_to_it() -> void:
	var parts := _start()
	var inventory: Inventory = parts[0]
	var seller: AutoSeller = parts[2]
	Events.sale_boost_requested.emit()
	Events.block_mined.emit(_dirt)
	for i in 19:
		Events.sale_boost_requested.emit()
	assert_eq(inventory.used(), 1, "one click short, and none counted with an empty bag")
	Events.sale_boost_requested.emit()
	assert_eq(inventory.used(), 0)
	var skill: SkillData = load("res://resources/skills/click_boost.tres")
	assert_eq(skill.parent, &"sell_speed")
	Events.skill_changed.emit(skill, 2)
	assert_eq(seller.click_seconds(), 1.0)
