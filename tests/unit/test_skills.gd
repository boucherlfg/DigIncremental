extends TestCase

var _catalog: SkillCatalog = load("res://resources/skill_catalog.tres")

## Price and parent of every skill.
const APPROVED := {
	&"damage": [5, &""],
	&"bag": [8, &"damage"],
	&"click_boost": [8, &"damage"],
	&"damage_2": [15, &"damage"],
	&"dirt_price": [12, &"click_boost"],
	&"auto_sell": [90, &"click_boost"],
	&"stone": [50, &"damage_2"],
	&"dirt_price_2": [60, &"dirt_price"],
	&"sell_speed": [35, &"stone"],
	&"reach": [30, &"stone"],
	&"multi": [60, &"stone"],
	&"fast_sell": [150, &"auto_sell"],
	&"dirt_speed": [40, &"auto_sell"],
	&"stone_price": [60, &"sell_speed"],
	&"jump": [30, &"reach"],
	&"click_boost_2": [40, &"sell_speed"],
	&"iron": [250, &"multi"],
	&"sell_speed_2": [80, &"sell_speed"],
	&"price": [100, &"stone_price"],
	&"bag_2": [40, &"jump"],
	&"stone_price_2": [300, &"stone_price"],
	&"air_jump": [50, &"jump"],
	&"jump_2": [90, &"iron"],
	&"damage_3": [90, &"iron"],
	&"iron_price": [200, &"iron"],
	&"stone_speed": [200, &"price"],
	&"bomb": [350, &"jump_2"],
	&"reach_2": [110, &"jump_2"],
	&"sell_speed_3": [300, &"iron_price"],
	&"air_jump_2": [100, &"jump_2"],
	&"gold": [1000, &"damage_3"],
	&"iron_price_2": [1000, &"iron_price"],
	&"heavy_pick": [250, &"bag_2"],
	&"price_2": [400, &"sell_speed_3"],
	&"multi_2": [130, &"reach_2"],
	&"bomb_2": [170, &"bomb"],
	&"bomb_radius": [150, &"bomb"],
	&"bomb_damage": [150, &"bomb"],
	&"multi_3": [400, &"gold"],
	&"click_boost_3": [300, &"gold"],
	&"damage_4": [1500, &"gold"],
	&"auto_speed": [300, &"stone_speed"],
	&"lucky_hit": [300, &"heavy_pick"],
	&"fast_sell_2": [400, &"auto_speed"],
	&"iron_speed": [1000, &"price_2"],
	&"gold_price": [800, &"click_boost_3"],
	&"bomb_cooldown": [300, &"damage_4"],
	&"crystal": [4000, &"multi_3"],
	&"heavy_pick_2": [1200, &"multi_2"],
	&"fast_sell_3": [1500, &"iron_speed"],
	&"click_boost_4": [1000, &"gold_price"],
	&"bag_3": [300, &"bomb_cooldown"],
	&"gold_price_2": [4000, &"gold_price"],
	&"bomb_3": [300, &"bomb_cooldown"],
	&"damage_5": [6000, &"crystal"],
	&"crystal_price": [2500, &"crystal"],
	&"obsidian": [16000, &"crystal"],
	&"extra_seller": [500, &"fast_sell_2"],
	&"lucky_hit_2": [1500, &"heavy_pick_2"],
	&"air_jump_3": [350, &"bag_3"],
	&"sell_speed_4": [1500, &"click_boost_4"],
	&"bomb_radius_2": [320, &"bomb_3"],
	&"bomb_damage_2": [320, &"bomb_3"],
	&"jump_3": [700, &"damage_5"],
	&"price_3": [3000, &"crystal_price"],
	&"crystal_price_2": [12500, &"crystal_price"],
	&"damage_6": [24000, &"obsidian"],
	&"obsidian_price": [10000, &"obsidian"],
	&"auto_speed_2": [1500, &"fast_sell_3"],
	&"bag_4": [1000, &"air_jump_3"],
	&"gold_speed": [5000, &"sell_speed_4"],
	&"reach_3": [700, &"jump_3"],
	&"click_boost_5": [4000, &"price_3"],
	&"air_jump_4": [900, &"jump_3"],
	&"bag_6": [16000, &"damage_6"],
	&"click_boost_6": [16000, &"obsidian_price"],
	&"obsidian_price_2": [50000, &"obsidian_price"],
	&"extra_seller_2": [2500, &"auto_speed_2"],
	&"bomb_damage_4": [1200, &"bag_4"],
	&"multi_4": [1000, &"reach_3"],
	&"sell_speed_5": [6000, &"click_boost_5"],
	&"bomb_damage_6": [20000, &"bag_6"],
	&"sell_speed_6": [24000, &"click_boost_6"],
	&"auto_speed_3": [7500, &"gold_speed"],
	&"bomb_4": [900, &"multi_4"],
	&"crystal_speed": [25000, &"sell_speed_5"],
	&"multi_5": [1500, &"multi_4"],
	&"obsidian_speed": [125000, &"sell_speed_6"],
	&"extra_seller_3": [12500, &"auto_speed_3"],
	&"heavy_pick_3": [6000, &"bomb_damage_4"],
	&"bag_5": [4000, &"bomb_4"],
	&"bomb_5": [1200, &"bomb_4"],
	&"lucky_hit_3": [7500, &"heavy_pick_3"],
	&"bomb_damage_5": [5000, &"bag_5"],
	&"bomb_cooldown_2": [900, &"bomb_damage_5"],
	&"bomb_cooldown_3": [1100, &"bomb_cooldown_2"],
	&"bomb_damage_3": [1000, &"bomb_cooldown_2"],
	&"bomb_radius_3": [1000, &"bomb_cooldown_2"],
}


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


func _own(ids: Array) -> void:
	for id: StringName in ids:
		Events.skill_changed.emit(_skill(id), true)


func test_the_tree_has_the_approved_links_and_prices() -> void:
	assert_eq(_catalog.skills.size(), APPROVED.size())
	var seen: Array[StringName] = [&""]
	for skill in _catalog.skills:
		assert_eq([skill.price, skill.parent], APPROVED.get(skill.id), str(skill.id))
		assert_eq(skill.parent in seen, true, "%s after its parent" % skill.id)
		seen.append(skill.id)


func test_the_milestones() -> void:
	var milestones: Array[String] = []
	for skill in _catalog.skills:
		if skill.milestone:
			milestones.append(String(skill.id))
	milestones.sort()
	assert_eq(milestones, ["auto_sell", "bomb", "crystal", "gold", "iron", "obsidian", "stone"] as Array[String])


func test_buying_takes_the_money_once() -> void:
	var tree := _make_tree(40)
	var wallet: Wallet = get_child(0)
	Events.skill_purchase_requested.emit(&"damage")
	Events.skill_purchase_requested.emit(&"damage")
	assert_eq(tree.is_owned(&"damage"), true)
	assert_eq(wallet.money, 35, "bought once")


func test_a_skill_too_dear_is_not_bought() -> void:
	var tree := _make_tree(4)
	Events.skill_purchase_requested.emit(&"damage")
	assert_eq(tree.is_owned(&"damage"), false)


func test_a_hidden_skill_cannot_be_bought() -> void:
	var tree := _make_tree(1000)
	Events.skill_purchase_requested.emit(&"bag")
	assert_eq(tree.is_owned(&"bag"), false)
	Events.skill_purchase_requested.emit(&"damage")
	Events.skill_purchase_requested.emit(&"bag")
	assert_eq(tree.is_owned(&"bag"), true)


func test_bag_and_price_skills() -> void:
	var inventory := Inventory.new()
	inventory.config = load("res://resources/inventory_config.tres")
	add(inventory)
	var wallet: Wallet = add(Wallet.new())
	_own([&"bag", &"price"])
	assert_eq(inventory.capacity(), 15)
	Events.blocks_sold.emit({load("res://resources/blocks/dirt.tres"): 2})
	assert_eq(wallet.money, 4, "twice the starting price")


func test_each_price_upgrade_adds_the_starting_price_once() -> void:
	var wallet: Wallet = add(Wallet.new())
	var stone: BlockType = load("res://resources/blocks/stone.tres")
	var iron: BlockType = load("res://resources/blocks/iron.tres")
	_own([&"stone_price"])
	Events.blocks_sold.emit({stone: 1, iron: 1})
	assert_eq(wallet.money, 10 + 25, "stone only")
	_own([&"price", &"price_2", &"price_3"])
	wallet.money = 0
	Events.blocks_sold.emit({stone: 1, iron: 1})
	assert_eq(wallet.money, 5 * 5 + 25 * 4)


func test_every_ore_has_its_own_price_upgrade() -> void:
	var level: LevelConfig = load("res://resources/level_config.tres")
	for block in level.blocks:
		var skill := _skill(StringName("%s_price" % block.id))
		var second := _skill(StringName("%s_price_2" % block.id))
		for node: SkillData in [skill, second]:
			assert_eq([node.effect_name(), node.amount], [StringName("price_%s" % block.id), 1.0])
		assert_eq(second.parent, skill.id)


func test_pickaxe_skills() -> void:
	var pickaxe := Pickaxe.new()
	pickaxe.config = load("res://resources/mining_config.tres")
	add(pickaxe)
	_own([&"damage", &"reach"])
	assert_eq(is_equal_approx(pickaxe.damage(), 2.6), true, "damage")
	assert_eq(pickaxe.reach(), 72.0)


func test_damage_and_blocks_on_the_tiles() -> void:
	var tiles := TileField.new()
	tiles.config = load("res://resources/level_config.tres")
	add(tiles)
	var centre := tiles.to_global(tiles.map_to_local(Vector2i(5, 2)))
	assert_eq(tiles.cells_for(centre).size(), 1, "one tile without the skill")
	_own([&"multi", &"multi_2", &"multi_3", &"multi_4"])
	assert_eq(tiles.cells_for(centre).size(), 5)
	Events.hit_requested.emit(centre, 10.0)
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
	_own([&"jump"])
	var higher: float = await _peak(player)
	assert_eq(higher - normal > 20.0, true, "%s then %s" % [normal, higher])
	_own([&"air_jump"])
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
	assert_eq(view.button_for(&"stone").visible, false)
	assert_eq(view.button_for(&"damage").text, "Damage I\nOWNED")
	assert_eq(view.button_for(&"bag").text, "Bag I\n\uE0008")


func test_skills_that_cannot_be_bought_are_grayed_out() -> void:
	var view := SkillTreeView.new()
	view.config = load("res://resources/shop_config.tres")
	add(view)
	Events.skill_changed.emit(_skill(&"damage"), false)
	var button := view.button_for(&"damage")
	Events.money_changed.emit(4)
	assert_eq(button.disabled, true, "too poor")
	assert_eq(button.modulate, view.config.locked_tint)
	Events.money_changed.emit(5)
	assert_eq(button.disabled, false, "affordable")
	assert_eq(button.modulate, Color.WHITE)
	Events.money_changed.emit(10000)
	Events.skill_changed.emit(_skill(&"damage"), true)
	assert_eq(button.disabled, true, "owned")


func _view_of(skills: Array[SkillData]) -> SkillTreeView:
	var view := SkillTreeView.new()
	view.config = load("res://resources/shop_config.tres")
	add(view)
	for skill in skills:
		Events.skill_changed.emit(skill, false)
	# It places them once they have all arrived.
	await get_tree().process_frame
	return view


func test_branches_spread_from_the_middle_without_overlapping() -> void:
	var view: SkillTreeView = await _view_of(_catalog.skills)
	var area := Rect2(Vector2.ZERO, view.custom_minimum_size)
	var boxes: Array[Rect2] = []
	for skill in _catalog.skills:
		var button := view.button_for(skill.id)
		var box := button.get_rect()
		assert_eq(area.encloses(box), true, "%s inside the area" % skill.id)
		assert_eq(button.get_minimum_size().x <= button.size.x, true, "%s text fits" % skill.id)
		for other in boxes:
			assert_eq(box.intersects(other), false, "%s overlaps nothing" % skill.id)
		boxes.append(box)


func test_the_root_is_in_the_middle_where_the_view_opens() -> void:
	var view: SkillTreeView = await _view_of(_catalog.skills)
	var root := view.button_for(&"damage")
	assert_eq(root.get_rect().get_center().is_equal_approx(view.custom_minimum_size / 2), true)


func test_the_shipped_trees_links_do_not_cross() -> void:
	var view: SkillTreeView = await _view_of(_catalog.skills)
	var parents := {}
	var placed := {}
	for skill in _catalog.skills:
		parents[skill.id] = skill.parent
		placed[skill.id] = view.button_for(skill.id).get_rect().get_center()
	assert_eq(RadialLayout.crossings(parents, placed), 0)


func test_crossing_links_are_counted() -> void:
	var parents := {&"a": &"", &"b": &"a", &"c": &"a", &"d": &"b"}
	var placed := {&"a": Vector2(0, 0), &"b": Vector2(10, 0), &"c": Vector2(5, 5), &"d": Vector2(10, 5)}
	assert_eq(RadialLayout.crossings(parents, placed), 0, "meeting at a node is not crossing")
	placed[&"c"] = Vector2(5, -5)
	placed[&"d"] = Vector2(0, -5)
	assert_eq(RadialLayout.crossings(parents, placed), 1)


func test_a_node_with_children_of_its_own_goes_farther_out() -> void:
	var parents := {&"root": &"", &"hub": &"root", &"leaf": &"root", &"a": &"hub", &"b": &"hub"}
	var placed := RadialLayout.offsets(parents, 10.0, 0.0, 1.0, {}, 0.0, 1.0, 5.0)
	assert_eq(is_equal_approx(placed[&"leaf"].length(), 10.0), true)
	assert_eq(is_equal_approx(placed[&"hub"].length(), 20.0), true, "five more for each child")


func test_any_tree_is_laid_out_without_settings_of_its_own() -> void:
	# Far more children under one parent than the shipped tree has anywhere.
	var skills: Array[SkillData] = []
	for i in 61:
		var skill := SkillData.new()
		skill.id = StringName("s%d" % i)
		skill.parent = &"" if i == 0 else &"s0" if i < 41 else &"s1"
		skill.display_name = "Skill %d" % i
		skills.append(skill)
	var view: SkillTreeView = await _view_of(skills)
	for i in skills.size():
		for j in i:
			var box := view.button_for(skills[i].id).get_rect()
			assert_eq(box.intersects(view.button_for(skills[j].id).get_rect()), false, "%d and %d" % [i, j])


func test_the_layout_fans_branches_out_from_the_root() -> void:
	var parents := {&"root": &"", &"a": &"root", &"b": &"root", &"far": &"a"}
	var placed := RadialLayout.offsets(parents, 10.0, 0.0)
	assert_eq(placed[&"root"], Vector2.ZERO)
	assert_eq(placed[&"a"].is_equal_approx(Vector2(0, 10)), true, "a")
	assert_eq(placed[&"b"].is_equal_approx(Vector2(0, -10)), true, "b")
	assert_eq(placed[&"far"].is_equal_approx(Vector2(0, 20)), true, "farther along its branch")


func test_evenness_gives_a_small_branch_more_room() -> void:
	# One branch with four tips beside one with a single tip.
	var parents := {&"root": &"", &"big": &"root", &"small": &"root",
		&"a": &"big", &"b": &"big", &"c": &"big", &"d": &"big"}
	var by_tips := RadialLayout.offsets(parents, 10.0, 0.0)
	var halved := RadialLayout.offsets(parents, 10.0, 0.0, 0.5)
	# The small branch lies in the middle of its slice: a fifth of the circle, then a third.
	assert_eq(is_equal_approx(by_tips[&"small"].angle(), -TAU / 10.0), true, str(by_tips[&"small"]))
	assert_eq(is_equal_approx(halved[&"small"].angle(), -TAU / 6.0), true, str(halved[&"small"]))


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
	_own([&"multi"])
	assert_eq(tiles.cells_for(at), [Vector2i(5, 2), Vector2i(6, 2)] as Array[Vector2i])
	_own([&"multi_2", &"multi_3", &"multi_4", &"multi_5"])
	assert_eq(tiles.cells_for(at).size(), 6)
	# With the tile under the point gone, the next closest takes its place.
	for id: StringName in [&"multi", &"multi_2", &"multi_3", &"multi_4", &"multi_5"]:
		Events.skill_changed.emit(_skill(id), false)
	tiles.erase_cell(Vector2i(5, 2))
	assert_eq(tiles.cells_for(at), [Vector2i(6, 2)] as Array[Vector2i])


func test_the_three_nodes_of_each_boost_add_up() -> void:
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
	for id: String in ["damage", "reach", "bag", "price", "sell_speed", "click_boost"]:
		_own([StringName(id), StringName(id + "_2"), StringName(id + "_3")])
	assert_eq(is_equal_approx(pickaxe.damage(), 5.8), true, "damage")
	assert_eq(pickaxe.reach(), 120.0)
	assert_eq(inventory.capacity(), 35)
	assert_eq(seller.seconds_for(load("res://resources/blocks/dirt.tres")), 4.0)
	assert_eq(is_equal_approx(seller.click_seconds(), 2.5), true, "click")
	Events.blocks_sold.emit({load("res://resources/blocks/dirt.tres"): 1})
	assert_eq(wallet.money, 4)


func test_the_later_nodes_keep_up_with_the_deeper_ores() -> void:
	var pickaxe := Pickaxe.new()
	pickaxe.config = load("res://resources/mining_config.tres")
	add(pickaxe)
	var inventory := Inventory.new()
	inventory.config = load("res://resources/inventory_config.tres")
	add(inventory)
	var satchel_damage := SkillBonus.new()
	for id: String in ["damage", "bag", "bomb_damage", "click_boost"]:
		for n in ["", "_2", "_3", "_4", "_5", "_6"]:
			_own([StringName(id + n)])
			satchel_damage.take(_skill(StringName(id + n)), true)
	assert_eq(is_equal_approx(pickaxe.damage(), 377.8), true, "damage")
	assert_eq(inventory.capacity(), 95)
	assert_eq(satchel_damage.of(&"bomb_damage"), 3130.0)
	assert_eq(satchel_damage.of(&"click_boost"), 76.5)


func test_the_last_selling_upgrades_halve_the_time() -> void:
	var seller := AutoSeller.new()
	seller.config = load("res://resources/sale_config.tres")
	add(seller)
	var crystal: BlockType = load("res://resources/blocks/crystal.tres")
	var expected := [3125.0, 1562.5, 781.25]
	for i in 3:
		_own([StringName("sell_speed_%d" % (i + 4))])
		assert_eq(seller.seconds_for(crystal), expected[i])


func test_the_fast_selling_upgrades_halve_every_blocks_time() -> void:
	var seller := AutoSeller.new()
	seller.config = load("res://resources/sale_config.tres")
	add(seller)
	var iron: BlockType = load("res://resources/blocks/iron.tres")
	_own([&"fast_sell", &"fast_sell_2", &"fast_sell_3"])
	assert_eq(seller.seconds_for(iron), 31.25)


func test_each_ore_has_an_upgrade_that_halves_its_selling_time_alone() -> void:
	var seller := AutoSeller.new()
	seller.config = load("res://resources/sale_config.tres")
	add(seller)
	var level: LevelConfig = load("res://resources/level_config.tres")
	for block in level.blocks:
		_own([StringName("%s_speed" % block.id)])
		assert_eq(seller.seconds_for(block), block.sell_seconds / 2.0, str(block.id))
		for other in level.blocks:
			if other != block:
				assert_eq(seller.seconds_for(other), other.sell_seconds, "%s alone" % block.id)
		Events.skill_changed.emit(_skill(StringName("%s_speed" % block.id)), false)


func test_no_skill_leads_to_more_than_three() -> void:
	var children := {}
	for skill in _catalog.skills:
		children[skill.parent] = children.get(skill.parent, 0) + 1
	for id: StringName in children:
		assert_eq(children[id] <= 3, true, "%s leads to %d" % [id, children[id]])


func test_each_heavy_pick_doubles_the_damage() -> void:
	var pickaxe := Pickaxe.new()
	pickaxe.config = load("res://resources/mining_config.tres")
	add(pickaxe)
	_own([&"damage"])
	var expected := [5.2, 10.4, 20.8]
	for i in 3:
		_own([&"heavy_pick" if i == 0 else StringName("heavy_pick_%d" % (i + 1))])
		assert_eq(is_equal_approx(pickaxe.damage(), expected[i]), true, str(pickaxe.damage()))


func test_lucky_hits_do_five_times_the_damage_a_share_of_the_time() -> void:
	var pickaxe := Pickaxe.new()
	pickaxe.config = load("res://resources/mining_config.tres")
	add(pickaxe)
	pickaxe.rng.seed = 1
	var dealt: Array[float] = []
	listen(Events.hit_requested, func(_at: Vector2, damage: float) -> void: dealt.append(damage))
	Events.player_moved.emit(Vector2.ZERO, true)
	for i in 100:
		Events.mine_requested.emit(Vector2.ZERO)
	assert_eq(dealt.count(1.0), 100, "never lucky without the upgrade")
	dealt.clear()
	_own([&"lucky_hit", &"lucky_hit_2", &"lucky_hit_3"])
	assert_eq(is_equal_approx(pickaxe.luck(), 0.3), true)
	for i in 1000:
		Events.mine_requested.emit(Vector2.ZERO)
	var lucky := dealt.count(5.0)
	assert_eq(lucky + dealt.count(1.0), 1000)
	assert_eq(lucky > 240 and lucky < 360, true, "about three in ten: %d" % lucky)


func test_each_extra_seller_sells_one_more_kind_at_once() -> void:
	var seller := AutoSeller.new()
	seller.config = load("res://resources/sale_config.tres")
	add(seller)
	seller.set_process(false)
	var blocks: Array[BlockType] = []
	var counts := {}
	for id: String in ["dirt", "stone", "iron"]:
		blocks.append(load("res://resources/blocks/%s.tres" % id))
		counts[blocks.back()] = 1
	var moved: Array[BlockType] = []
	listen(Events.sale_progressed, func(block: BlockType, _fraction: float) -> void: moved.append(block))
	_own([&"auto_sell"])
	Events.inventory_changed.emit(counts, 3, 5)
	seller._process(1.0)
	assert_eq(moved, [blocks[0]] as Array[BlockType])
	moved.clear()
	_own([&"extra_seller", &"extra_seller_2"])
	seller._process(1.0)
	assert_eq(moved, blocks)


func test_each_auto_speed_doubles_the_clock_but_not_the_clicks() -> void:
	var seller := AutoSeller.new()
	seller.config = load("res://resources/sale_config.tres")
	add(seller)
	seller.set_process(false)
	var dirt: BlockType = load("res://resources/blocks/dirt.tres")
	var progress: Array[float] = []
	listen(Events.sale_progressed, func(_block: BlockType, fraction: float) -> void: progress.append(fraction))
	_own([&"auto_sell", &"auto_speed", &"auto_speed_2", &"auto_speed_3"])
	Events.inventory_changed.emit({dirt: 1}, 1, 5)
	seller._process(0.5)
	assert_eq(progress.back(), 0.4, "eight times as fast")
	Events.sale_boost_requested.emit(dirt)
	assert_eq(progress.back(), 0.5, "a click still counts one second")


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
	_own([&"multi", &"multi_2", &"multi_3", &"multi_4", &"multi_5"])
	for i in 3:
		Events.block_mined.emit(dirt)
	Events.target_requested.emit(at)
	assert_eq(targets.back(), 2, "room for two")
	Events.hit_requested.emit(at, 10.0)
	assert_eq(inventory.used(), 5, "both kept")
	assert_eq(tiles.get_used_cells().size(), 160 * tiles.config.rows_ahead - 2, "none wasted")
	Events.target_requested.emit(at)
	assert_eq(targets.back(), 0, "full")
	Events.mine_refused.emit(at)
	assert_eq(refused, [1] as Array[int], "one tile flashes")
