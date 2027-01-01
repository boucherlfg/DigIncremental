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


func test_sells_one_block_every_five_seconds() -> void:
	var parts := _start()
	var inventory: Inventory = parts[0]
	var wallet: Wallet = parts[1]
	var seller: AutoSeller = parts[2]
	for i in 3:
		Events.block_mined.emit(_dirt)
	seller._process(4.9)
	assert_eq(inventory.used(), 3, "not yet")
	seller._process(0.2)
	assert_eq(inventory.used(), 2)
	assert_eq(wallet.money, 1)
	seller._process(5.0)
	seller._process(5.0)
	assert_eq(inventory.used(), 0)
	assert_eq(wallet.money, 3)


func test_time_with_an_empty_bag_does_not_count() -> void:
	var parts := _start()
	var inventory: Inventory = parts[0]
	var seller: AutoSeller = parts[2]
	seller._process(10.0)
	Events.block_mined.emit(_dirt)
	seller._process(4.5)
	assert_eq(inventory.used(), 1)


func test_the_shipped_scene_sells_on_its_own() -> void:
	var main: Node = add(load("res://src/main/main.tscn").instantiate())
	await physics_frames(2)
	Events.block_mined.emit(_dirt)
	await get_tree().create_timer(5.3).timeout
	assert_eq((main.get_node("Inventory") as Inventory).used(), 0)
	assert_eq((main.get_node("Wallet") as Wallet).money, 1)


func test_each_level_of_the_upgrade_takes_a_second_off() -> void:
	var parts := _start()
	var inventory: Inventory = parts[0]
	var seller: AutoSeller = parts[2]
	var skill: SkillData = load("res://resources/skills/sell_speed.tres")
	assert_eq(skill.parent, &"stone")
	Events.skill_changed.emit(skill, 2)
	assert_eq(seller.seconds_per_block(), 3.0)
	for i in 3:
		Events.block_mined.emit(_dirt)
	seller._process(3.1)
	assert_eq(inventory.used(), 2)
	Events.skill_changed.emit(skill, 5)
	assert_eq(seller.seconds_per_block(), seller.config.min_seconds, "almost instant")
	seller._process(0.25)
	assert_eq(inventory.used(), 0)
