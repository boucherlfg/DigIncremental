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
	var counts: Array[float] = [0.0, 0.0, 0.0, 0.0, 0.0]
	for x in _level.columns:
		for y in range(from_row, from_row + rows):
			counts[ores.index_at(Vector2i(x, y))] += 1.0 / (_level.columns * rows)
	return counts


func test_the_five_blocks_get_deeper_tougher_and_dearer() -> void:
	var expected := [["dirt", 0, 5.0, 1], ["stone", 7, 25.0, 3], ["iron", 20, 125.0, 8],
		["gold", 60, 625.0, 20], ["crystal", 200, 3125.0, 60]]
	assert_eq(_level.blocks.size(), 5)
	for i in range(1, 5):
		assert_eq(_level.blocks[i].hits, _level.blocks[i - 1].hits * 5, "five times the one before")
	for i in expected.size():
		var block := _level.blocks[i]
		assert_eq([str(block.id), block.depth, block.hits, block.price], expected[i])


func test_no_block_lies_above_its_depth() -> void:
	var ores := OreMap.new(_level)
	var too_high := 0
	for x in _level.columns:
		for y in _level.rows:
			if y < _level.blocks[ores.index_at(Vector2i(x, y))].depth:
				too_high += 1
	assert_eq(too_high, 0)


func test_the_newest_ore_clumps_in_the_rock_before_it() -> void:
	var shallow := _shares(7, 13)
	assert_eq(shallow[0] > 0.7, true, "dirt is the rock: %s" % [shallow])
	assert_eq(shallow[1] > 0.08 and shallow[1] < 0.3, true, "stone clumps: %s" % [shallow])
	var deep := _shares(1500, 50)
	assert_eq(deep[3] > 0.65, true, "gold is the rock: %s" % [deep])
	assert_eq(deep[4] > 0.08 and deep[4] < 0.3, true, "crystal clumps: %s" % [deep])
	for i in 3:
		assert_eq(deep[i] > 0.0 and deep[i] < 0.08, true, "older ones here and there: %s" % [deep])


func test_the_ground_shows_and_breaks_by_its_block() -> void:
	var tiles := _make_tiles()
	var ores := OreMap.new(_level)
	# The first iron in the row, which nobody may mine yet.
	var cell := Vector2i(-1, 30)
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
	Events.hit_requested.emit(at, 25.0)
	assert_eq(damaged, [0.2] as Array[float], "a fifth of 125")
	Events.hit_requested.emit(at, 100.0)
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
			&"multi_3", &"crystal"]:
		Events.skill_purchase_requested.emit(id)
		assert_eq(tree.is_owned(id), true, str(id))
	var prices: Array[int] = []
	for id: String in ["stone", "iron", "gold", "crystal"]:
		prices.append(_skill(id).price)
		assert_eq(_skill(id).milestone, true, id)
	assert_eq(prices, [50, 250, 1000, 4000] as Array[int])
