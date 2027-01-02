extends TestCase

var _level: LevelConfig = load("res://resources/level_config.tres")


func _block(id: String) -> BlockType:
	return load("res://resources/blocks/%s.tres" % id)


func _skill(id: String) -> SkillData:
	return load("res://resources/skills/%s.tres" % id)


func _make_tiles() -> TileField:
	var tiles := TileField.new()
	tiles.config = _level
	add(tiles)
	return tiles


## How much of the ground each block makes up, over a band of rows.
func _shares(from_row: int, rows: int) -> Array[float]:
	var ores := OreMap.new(_level)
	var counts: Array[float] = [0.0, 0.0, 0.0, 0.0, 0.0, 0.0]
	for x in _level.columns:
		for y in range(from_row, from_row + rows):
			counts[ores.index_at(Vector2i(x, y))] += 1.0 / (_level.columns * rows)
	return counts


func test_the_six_blocks_get_deeper_tougher_and_dearer() -> void:
	var expected := [["dirt", 0, 10.0, 1], ["stone", 10, 50.0, 5], ["iron", 50, 250.0, 25],
		["gold", 250, 1250.0, 125], ["crystal", 1250, 6250.0, 625], ["obsidian", 2000, 31250.0, 3125]]
	assert_eq(_level.blocks.size(), 6)
	for i in range(1, 6):
		assert_eq(_level.blocks[i].hits, _level.blocks[i - 1].hits * 5, "five times the one before")
		assert_eq(_level.blocks[i].price, _level.blocks[i - 1].price * 5, "worth five times the one before")
	for i in expected.size():
		var block := _level.blocks[i]
		assert_eq([str(block.id), block.peak_depth, block.hits, block.price], expected[i])


func test_each_ore_fills_half_the_ground_at_its_peak() -> void:
	for i in range(1, 5):
		var block := _level.blocks[i]
		var rows := maxi(block.peak_depth / 10, 3)
		var shares := _shares(block.peak_depth - rows / 2, rows)
		assert_eq(shares[i] > 0.4 and shares[i] < 0.62, true, "%s: %s" % [block.id, shares])
		# Obsidian, the last block, reaches up into Crystal's depths.
		var obsidian := shares[5] if i != 5 else 0.0
		assert_eq(shares[0] + shares[i] + obsidian > 0.95, true, "the rest is dirt: %s" % [shares])


func test_obsidian_is_rarer_than_crystal_and_found_at_the_end() -> void:
	var shares := _shares(_level.rows - 100, 100)
	assert_eq(shares[5] > 0.12 and shares[5] < 0.28, true, str(shares))
	assert_eq(_shares(0, 300)[5], 0.0, "none near the top")


func test_each_ore_thins_out_on_both_sides_of_its_peak() -> void:
	var ores := OreMap.new(_level)
	for i in range(1, 6):
		var peak := _level.blocks[i].peak_depth
		var width := peak * _level.ore_spread
		assert_eq(ores.chance_at(i, peak), _level.blocks[i].abundance, "peak")
		assert_eq(is_equal_approx(ores.chance_at(i, peak + width), ores.chance_at(i, peak - width)), true, "even")
		assert_eq(ores.chance_at(i, peak + width) < ores.chance_at(i, peak + width / 2.0), true, "falling")
		assert_eq(ores.chance_at(i, peak + width * 2.5), 0.0, "gone deeper")
		assert_eq(ores.chance_at(i, peak - width * 2.5), 0.0, "none near the surface")


func test_the_ground_shows_and_breaks_by_its_block() -> void:
	var tiles := _make_tiles()
	var ores := OreMap.new(_level)
	# The first iron in the row, which nobody may mine yet.
	var cell := Vector2i(-1, 50)
	for x in _level.columns:
		if ores.index_at(Vector2i(x, cell.y)) == 2:
			cell.x = x
			break
	assert_eq(tiles.block_at(cell), _block("iron"))
	var at := tiles.to_global(tiles.map_to_local(cell))
	var mined: Array[BlockType] = []
	listen(Events.block_mined, func(block: BlockType) -> void: mined.append(block))
	var refused: Array[Vector2i] = []
	listen(Events.cells_refused, func(cells: Array[Vector2i]) -> void: refused.append_array(cells))
	var damaged: Array[float] = []
	listen(Events.tile_damaged, func(_cell: Vector2i, part: float) -> void: damaged.append(part))
	assert_eq(tiles.cells_for(at).size(), 0, "locked: not targeted")
	Events.hit_requested.emit(at, 5.0)
	assert_eq(damaged.size(), 0, "locked: not damaged")
	assert_eq(refused, [cell] as Array[Vector2i], "flashes instead")
	Events.skill_changed.emit(_skill("iron"), true)
	Events.hit_requested.emit(at, 50.0)
	assert_eq(damaged, [0.2] as Array[float], "a fifth of 250")
	Events.hit_requested.emit(at, 200.0)
	assert_eq(mined, [_block("iron")] as Array[BlockType])


func test_extra_blocks_skip_the_locked_ones() -> void:
	var tiles := _make_tiles()
	var ores := OreMap.new(_level)
	var cell := Vector2i.ZERO
	# A dirt tile with stone right beside it.
	for x in _level.columns - 1:
		for y in range(7, 20):
			if cell == Vector2i.ZERO and ores.index_at(Vector2i(x, y)) == 0 and ores.index_at(Vector2i(x + 1, y)) == 1:
				cell = Vector2i(x, y)
	for id: String in ["multi", "multi_2", "multi_3", "multi_4", "multi_5"]:
		Events.skill_changed.emit(_skill(id), true)
	var at := tiles.to_global(tiles.map_to_local(cell))
	var found := tiles.cells_for(at)
	assert_eq(found.size(), 6)
	for target in found:
		assert_eq(tiles.block_at(target), _block("dirt"))
	Events.skill_changed.emit(_skill("stone"), true)
	assert_eq(Vector2i(cell.x + 1, cell.y) in tiles.cells_for(at), true)


func test_cracks_follow_the_share_of_damage() -> void:
	var cracks := CrackLayer.new()
	cracks.config = _level
	add(cracks)
	var stages: Array[int] = []
	for part: float in [0.2, 0.4, 0.6, 0.8, 0.99, 1.0]:
		Events.tile_damaged.emit(Vector2i.ZERO, part)
		stages.append(cracks.stage_of(Vector2i.ZERO))
	assert_eq(stages, [0, 1, 2, 3, 3, -1] as Array[int])


func test_each_block_throws_its_own_debris() -> void:
	var burst := DebrisBurst.new()
	burst.config = load("res://resources/effects_config.tres")
	add(burst)
	Events.tile_broken.emit(Vector2.ZERO, _block("gold"))
	assert_eq((burst.get_child(0) as Sprite2D).texture, _block("gold").debris_texture)


func test_the_unlocks_are_chained_up_the_tree() -> void:
	var wallet: Wallet = add(Wallet.new())
	wallet.money = 100000
	var tree := SkillTree.new()
	tree.catalog = load("res://resources/skill_catalog.tres")
	add(tree)
	for id: StringName in [&"damage", &"multi", &"iron"]:
		Events.skill_purchase_requested.emit(id)
	assert_eq(tree.is_owned(&"iron"), false, "stone comes first")
	for id: StringName in [&"damage_2", &"stone", &"multi", &"iron", &"damage_3", &"gold",
			&"multi_3", &"crystal", &"obsidian"]:
		Events.skill_purchase_requested.emit(id)
		assert_eq(tree.is_owned(id), true, str(id))
	var prices: Array[int] = []
	for id: String in ["stone", "iron", "gold", "crystal", "obsidian"]:
		prices.append(_skill(id).price)
		assert_eq(_skill(id).milestone, true, id)
	assert_eq(prices, [50, 250, 1000, 4000, 16000] as Array[int])
