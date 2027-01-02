extends TestCase

var _catalog: SkillCatalog = load("res://resources/skill_catalog.tres")


func _skill(id: StringName) -> SkillData:
	for skill in _catalog.skills:
		if skill.id == id:
			return skill
	return null


func _make_tree(money: int) -> SkillTree:
	var wallet: Wallet = add(Wallet.new())
	wallet.money = money
	var tree := SkillTree.new()
	tree.catalog = _catalog
	add(tree)
	return tree


func test_every_skill_has_rising_prices_and_follows_its_parent() -> void:
	var seen: Array[StringName] = [&""]
	for skill in _catalog.skills:
		# Most are split in two nodes of three levels. Each extra jump, block and bomb is a node of its
		# own, and a milestone is bought once.
		var levels := 3
		if skill.milestone or skill.effect in [&"air_jump", &"multi", &"bombs"]:
			levels = 1
		assert_eq(skill.costs.size(), levels, str(skill.id))
		for i in levels - 1:
			assert_eq(skill.costs[i] < skill.costs[i + 1], true, str(skill.id))
		assert_eq(skill.parent in seen, true, str(skill.id))
		seen.append(skill.id)


## How many steps a skill lies from the root.
func _depth(skill: SkillData) -> int:
	return 0 if skill.parent == &"" else 1 + _depth(_skill(skill.parent))


func test_prices_double_with_each_step_away_from_the_root() -> void:
	# The extra jumps, blocks and bombs are single levels with prices of their own to start from.
	var jumps := {&"air_jump": 5, &"air_jump_2": 13, &"air_jump_3": 30, &"air_jump_4": 75,
		&"multi": 5, &"multi_2": 13, &"multi_3": 30, &"multi_4": 75, &"multi_5": 188,
		&"bomb_2": 5, &"bomb_3": 13, &"bomb_4": 30, &"bomb_5": 75}
	for skill in _catalog.skills:
		if skill.milestone:
			continue
		var times := 1 << _depth(skill)
		var base: Array = [jumps[skill.id]] if jumps.has(skill.id) else [5, 13, 30]
		var expected := base.map(func(price: int) -> int: return price * times)
		assert_eq(Array(skill.costs), expected, str(skill.id))


func test_buying_takes_the_money_and_raises_the_level() -> void:
	var tree := _make_tree(40)
	var wallet: Wallet = get_child(0)
	Events.skill_purchase_requested.emit(&"damage")
	Events.skill_purchase_requested.emit(&"damage")
	Events.skill_purchase_requested.emit(&"damage")
	assert_eq(tree.level_of(&"damage"), 2, "the third costs too much")
	assert_eq(wallet.money, 22)


func test_a_hidden_skill_cannot_be_bought() -> void:
	var tree := _make_tree(1000)
	Events.skill_purchase_requested.emit(&"bag")
	assert_eq(tree.level_of(&"bag"), 0)
	Events.skill_purchase_requested.emit(&"damage")
	Events.skill_purchase_requested.emit(&"bag")
	assert_eq(tree.level_of(&"bag"), 1)


func test_no_skill_goes_past_its_last_level() -> void:
	var tree := _make_tree(10000)
	for i in 7:
		Events.skill_purchase_requested.emit(&"damage")
	assert_eq(tree.level_of(&"damage"), 3)


func test_bag_and_price_skills() -> void:
	var inventory := Inventory.new()
	inventory.config = load("res://resources/inventory_config.tres")
	add(inventory)
	var wallet: Wallet = add(Wallet.new())
	Events.skill_changed.emit(_skill(&"bag"), 2)
	Events.skill_changed.emit(_skill(&"price"), 3)
	assert_eq(inventory.capacity(), 15)
	Events.blocks_sold.emit({load("res://resources/blocks/dirt.tres"): 2})
	assert_eq(wallet.money, 8)


func test_pickaxe_skills() -> void:
	var pickaxe := Pickaxe.new()
	pickaxe.config = load("res://resources/mining_config.tres")
	add(pickaxe)
	for id: StringName in [&"damage", &"speed", &"reach"]:
		Events.skill_changed.emit(_skill(id), 5)
	assert_eq(is_equal_approx(pickaxe.damage(), 5.0), true, "damage")
	assert_eq(is_equal_approx(pickaxe.cooldown(), 0.25), true, "cooldown")
	assert_eq(pickaxe.reach(), 108.0)


func test_damage_and_blocks_on_the_tiles() -> void:
	var tiles := TileField.new()
	tiles.config = load("res://resources/level_config.tres")
	add(tiles)
	var centre := tiles.to_global(tiles.map_to_local(Vector2i(5, 2)))
	assert_eq(tiles.cells_for(centre).size(), 1, "one tile without the skill")
	Events.skill_changed.emit(_skill(&"multi"), 4)
	assert_eq(tiles.cells_for(centre).size(), 5)
	Events.hit_requested.emit(centre, 5.0)
	assert_eq(tiles.has_tile(Vector2i(5, 2)), false)
	assert_eq(tiles.has_tile(Vector2i(6, 2)), false)
	assert_eq(tiles.has_tile(Vector2i(6, 3)), true)


func _peak(player: Player) -> float:
	var ground := player.position.y
	Events.jump_requested.emit()
	var highest := ground
	for frame in 90:
		await physics_frames(1)
		highest = minf(highest, player.position.y)
	return ground - highest


func test_jump_skills() -> void:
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
	var normal: float = await _peak(player)
	Events.skill_changed.emit(_skill(&"jump"), 2)
	var higher: float = await _peak(player)
	assert_eq(higher - normal > 20.0, true, "%s then %s" % [normal, higher])
	Events.skill_changed.emit(_skill(&"air_jump"), 1)
	Events.jump_requested.emit()
	await physics_frames(20)
	Events.jump_requested.emit()
	await physics_frames(2)
	assert_eq(player.velocity.y < -200.0, true, "jumped again in the air")
	await physics_frames(10)
	var falling := player.velocity.y
	Events.jump_requested.emit()
	await physics_frames(2)
	assert_eq(player.velocity.y > falling, true, "only one extra")


func test_the_menu_shows_skills_as_their_parents_are_bought() -> void:
	var main: Node = add(load("res://src/main/main.tscn").instantiate())
	await physics_frames(2)
	var view: SkillTreeView = (main.get_node("Hud/ShopMenu") as ShopMenu).tree
	assert_eq(view.button_for(&"damage").visible, true)
	assert_eq(view.button_for(&"bag").visible, false)
	(main.get_node("Wallet") as Wallet).money = 100
	Events.money_changed.emit(100)
	view.button_for(&"damage").pressed.emit()
	assert_eq(view.button_for(&"bag").visible, true)
	assert_eq(view.button_for(&"multi").visible, false)
	assert_eq(view.button_for(&"damage").text, "Damage +0.8\n1/3  \uE00013")


func test_skills_that_cannot_be_bought_are_grayed_out() -> void:
	var view := SkillTreeView.new()
	view.config = load("res://resources/shop_config.tres")
	add(view)
	Events.skill_changed.emit(_skill(&"damage"), 0)
	var button := view.button_for(&"damage")
	Events.money_changed.emit(4)
	assert_eq(button.disabled, true, "too poor")
	assert_eq(button.modulate, view.config.locked_tint)
	Events.money_changed.emit(5)
	assert_eq(button.disabled, false, "affordable")
	assert_eq(button.modulate, Color.WHITE)
	Events.money_changed.emit(10000)
	Events.skill_changed.emit(_skill(&"damage"), 5)
	assert_eq(button.disabled, true, "maxed")


func test_branches_spread_from_the_middle_without_overlapping() -> void:
	var view := SkillTreeView.new()
	view.config = load("res://resources/shop_config.tres")
	add(view)
	for skill in _catalog.skills:
		Events.skill_changed.emit(skill, 5)
	var area := Rect2(Vector2.ZERO, view.config.tree_size)
	var places: Array[Rect2] = []
	for skill in _catalog.skills:
		var place := view.button_for(skill.id).get_rect()
		var size := view.config.milestone_size if skill.milestone else view.config.skill_size
		assert_eq(place.size.is_equal_approx(size), true, "%s text does not fit" % skill.id)
		assert_eq(area.encloses(place), true, "%s is outside" % skill.id)
		for other in places:
			assert_eq(place.intersects(other), false, "%s overlaps" % skill.id)
		places.append(place)


func test_the_layout_fans_branches_out_from_the_root() -> void:
	var parents := {&"root": &"", &"a": &"root", &"b": &"root", &"far": &"a"}
	var placed := RadialLayout.offsets(parents, Vector2(10, 10), 0.0)
	assert_eq(placed[&"root"], Vector2.ZERO)
	assert_eq(placed[&"a"].is_equal_approx(Vector2(0, 10)), true, "a")
	assert_eq(placed[&"b"].is_equal_approx(Vector2(0, -10)), true, "b")
	assert_eq(placed[&"far"].is_equal_approx(Vector2(0, 20)), true, "farther along its branch")


func test_skill_nodes_are_opaque() -> void:
	var config: ShopConfig = load("res://resources/shop_config.tres")
	var image := config.node.get_image()
	for x in image.get_width():
		for y in image.get_height():
			assert_eq(image.get_pixel(x, y).a, 1.0, "%d, %d" % [x, y])
	assert_eq(config.locked_tint.a, 1.0)


func test_each_swing_takes_the_closest_blocks_however_many_are_allowed() -> void:
	var tiles := TileField.new()
	tiles.config = load("res://resources/level_config.tres")
	add(tiles)
	# Just inside the right edge of (5, 2), so that (6, 2) is the next closest.
	var at := tiles.to_global(Vector2(71.0, 30.0))
	assert_eq(tiles.cells_for(at), [Vector2i(5, 2)] as Array[Vector2i])
	Events.skill_changed.emit(_skill(&"multi"), 1)
	assert_eq(tiles.cells_for(at), [Vector2i(5, 2), Vector2i(6, 2)] as Array[Vector2i])
	Events.skill_changed.emit(_skill(&"multi"), 30)
	assert_eq(tiles.cells_for(at).size(), 31)
	# With the tile under the point gone, the next closest takes its place.
	Events.skill_changed.emit(_skill(&"multi"), 0)
	tiles.erase_cell(Vector2i(5, 2))
	assert_eq(tiles.cells_for(at), [Vector2i(6, 2)] as Array[Vector2i])


func test_each_of_the_five_blocks_nodes_is_bought_once() -> void:
	var tree := _make_tree(1000000)
	for id: StringName in [&"damage", &"damage", &"damage", &"stone", &"speed",
			&"bag", &"bag", &"bag", &"iron", &"reach"]:
		Events.skill_purchase_requested.emit(id)
	var nodes: Array[StringName] = [&"multi", &"multi_2", &"multi_3", &"multi_4", &"multi_5"]
	for i in 3:
		for id in nodes:
			Events.skill_purchase_requested.emit(id)
	for id in nodes:
		assert_eq(tree.level_of(id), 1, str(id))
	var tiles := TileField.new()
	tiles.config = load("res://resources/level_config.tres")
	add(tiles)
	for id in nodes:
		Events.skill_changed.emit(_skill(id), 1)
	assert_eq(tiles.cells_for(tiles.to_global(tiles.map_to_local(Vector2i(20, 3)))).size(), 6)


func test_both_halves_of_a_skill_add_up() -> void:
	var pickaxe := Pickaxe.new()
	pickaxe.config = load("res://resources/mining_config.tres")
	add(pickaxe)
	var inventory := Inventory.new()
	inventory.config = load("res://resources/inventory_config.tres")
	add(inventory)
	var wallet: Wallet = add(Wallet.new())
	var seller := AutoSeller.new()
	seller.config = load("res://resources/sale_config.tres")
	add(seller)
	for id: StringName in [&"damage", &"speed", &"reach", &"bag", &"price",
			&"sell_speed", &"click_boost"]:
		Events.skill_changed.emit(_skill(id), 3)
		Events.skill_changed.emit(_skill(StringName(id + "_2")), 3)
	assert_eq(is_equal_approx(pickaxe.damage(), 5.8), true, "damage")
	assert_eq(is_equal_approx(pickaxe.cooldown(), 0.1), true, "cooldown")
	assert_eq(pickaxe.reach(), 120.0)
	assert_eq(inventory.capacity(), 35)
	assert_eq(seller.seconds_for(load("res://resources/blocks/dirt.tres")), 4.0)
	assert_eq(is_equal_approx(seller.click_seconds(), 2.5), true, "click")
	Events.blocks_sold.emit({load("res://resources/blocks/dirt.tres"): 1})
	assert_eq(wallet.money, 7)


func test_no_more_blocks_are_targeted_than_the_bag_has_room_for() -> void:
	var tiles := TileField.new()
	tiles.config = load("res://resources/level_config.tres")
	add(tiles)
	var inventory := Inventory.new()
	inventory.config = load("res://resources/inventory_config.tres")
	add(inventory)
	var dirt: BlockType = load("res://resources/blocks/dirt.tres")
	var targets: Array[int] = []
	listen(Events.cells_targeted, func(cells: Array[Vector2i]) -> void: targets.append(cells.size()))
	var refused: Array[int] = []
	listen(Events.cells_refused, func(cells: Array[Vector2i]) -> void: refused.append(cells.size()))
	var at := tiles.to_global(tiles.map_to_local(Vector2i(5, 2)))
	Events.skill_changed.emit(_skill(&"multi"), 9)
	for i in 3:
		Events.block_mined.emit(dirt)
	Events.target_requested.emit(at)
	assert_eq(targets.back(), 2, "room for two")
	Events.hit_requested.emit(at, 5.0)
	assert_eq(inventory.used(), 5, "both kept")
	assert_eq(tiles.get_used_cells().size(), 160 * tiles.config.rows_ahead - 2, "none wasted")
	Events.target_requested.emit(at)
	assert_eq(targets.back(), 0, "full")
	Events.mine_refused.emit(at)
	assert_eq(refused, [1] as Array[int], "one tile flashes")
