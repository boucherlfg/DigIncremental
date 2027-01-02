extends TestCase

var _config: BombConfig = load("res://resources/bomb_config.tres")
var _level: LevelConfig = load("res://resources/level_config.tres")


func _skill(id: String) -> SkillData:
	return load("res://resources/skills/%s.tres" % id)


func _make_satchel() -> BombSatchel:
	var satchel := BombSatchel.new()
	satchel.config = _config
	satchel.level = _level
	add(satchel)
	satchel.set_process(false)
	return satchel


func _make_tiles() -> TileField:
	var tiles := TileField.new()
	tiles.config = _level
	add(tiles)
	return tiles


func test_bombs_are_thrown_the_way_asked_and_come_back_one_at_a_time() -> void:
	var satchel := _make_satchel()
	var thrown: Array[Vector2] = []
	listen(Events.bomb_thrown, func(_from: Vector2, direction: Vector2, _radius: float, _damage: float) -> void:
		thrown.append(direction))
	Events.player_moved.emit(Vector2(100, 100), true)
	Events.bomb_throw_requested.emit(Vector2(100, 50))
	assert_eq(thrown.size(), 0, "none bought")
	Events.skill_changed.emit(_skill("bomb"), 1)
	Events.skill_changed.emit(_skill("bomb_2"), 1)
	assert_eq(satchel.ready_bombs(), 2)
	Events.bomb_throw_requested.emit(Vector2(100, 50))
	# With no point given, the way last pointed.
	Events.aim_changed.emit(Vector2(40, 100))
	Events.bomb_throw_requested.emit(Vector2.INF)
	Events.bomb_throw_requested.emit(Vector2.INF)
	assert_eq(thrown, [Vector2.UP, Vector2.LEFT] as Array[Vector2])
	satchel._process(9.9)
	assert_eq(satchel.ready_bombs(), 0)
	satchel._process(0.2)
	assert_eq(satchel.ready_bombs(), 1)
	satchel._process(10.0)
	assert_eq(satchel.ready_bombs(), 2)


func test_upgrades_widen_strengthen_and_hasten_the_bombs() -> void:
	var satchel := _make_satchel()
	assert_eq([satchel.radius(), satchel.damage(), satchel.cooldown()], [24.0, 10.0, 10.0])
	for id: String in ["bomb_radius", "bomb_damage", "bomb_cooldown"]:
		Events.skill_changed.emit(_skill(id), 3)
		Events.skill_changed.emit(_skill(id + "_2"), 3)
	assert_eq([satchel.radius(), satchel.damage(), satchel.cooldown()], [60.0, 40.0, 4.0])


func test_the_tree_sells_one_bomb_milestone_and_four_more() -> void:
	var milestone := _skill("bomb")
	assert_eq([milestone.parent, milestone.costs, milestone.milestone], [&"stone", [100] as Array[int], true])
	for id: String in ["bomb_2", "bomb_3", "bomb_4", "bomb_5", "bomb_radius", "bomb_damage",
			"bomb_cooldown"]:
		var skill := _skill(id)
		var after_bombs := skill.parent == &"bomb" or skill.requires == &"bomb"
		assert_eq(after_bombs, true, id)


func test_a_thrown_bomb_lands_and_goes_off_after_its_fuse() -> void:
	var level := Level.new()
	level.config = _level
	add(level)
	var tiles := _make_tiles()
	var thrower := BombThrower.new()
	thrower.config = _config
	add(thrower)
	var blasts: Array[Vector2] = []
	listen(Events.bomb_exploded, func(at: Vector2, _radius: float, _damage: float) -> void: blasts.append(at))
	var floor_y := tiles.to_global(Vector2.ZERO).y
	Events.bomb_thrown.emit(Vector2(300, floor_y - 40), Vector2.RIGHT, 24.0, 10.0)
	await physics_frames(70)
	assert_eq(blasts.size(), 0, "still fizzing")
	await physics_frames(40)
	assert_eq(blasts.size(), 1)
	if blasts.size() == 1:
		assert_eq(blasts[0].x > 320.0, true, "flew right: %s" % blasts[0])
		assert_eq(blasts[0].y < floor_y and blasts[0].y > floor_y - 20.0, true, "on the ground: %s" % blasts[0])
	assert_eq(thrower.get_child_count(), 0)


func test_a_blast_harms_every_unlocked_tile_within_its_radius() -> void:
	var tiles := _make_tiles()
	var damaged: Array[Vector2i] = []
	listen(Events.tile_damaged, func(cell: Vector2i, _part: float) -> void: damaged.append(cell))
	var centre := tiles.to_global(tiles.map_to_local(Vector2i(20, 3)))
	Events.bomb_exploded.emit(centre, 24.0, 2.0)
	assert_eq(damaged.size(), 13, "a disc two tiles out")
	assert_eq(Vector2i(20, 5) in damaged, true)
	assert_eq(Vector2i(22, 5) in damaged, false, "the corner")
	# Down where the stone lies, which is still locked.
	damaged.clear()
	Events.bomb_exploded.emit(tiles.to_global(tiles.map_to_local(Vector2i(20, 15))), 36.0, 1.0)
	for cell in damaged:
		assert_eq(tiles.block_at(cell).unlock, &"", str(cell))


func test_the_button_shows_once_there_are_bombs() -> void:
	var button := BombButton.new()
	button.config = _config
	add(button)
	assert_eq(button.visible, false)
	Events.bombs_changed.emit(1, 2)
	assert_eq(button.visible, true)
	var asked: Array[Vector2] = []
	listen(Events.bomb_throw_requested, func(at: Vector2) -> void: asked.append(at))
	button.pressed.emit()
	assert_eq(asked, [Vector2.INF] as Array[Vector2])


func test_one_pip_per_bomb_lit_while_it_is_ready() -> void:
	var pips := BombPips.new()
	pips.config = load("res://resources/bomb_pips.tres")
	add(pips)
	assert_eq(pips.get_child_count(), 0, "none bought")
	Events.bombs_changed.emit(1, 3)
	var lit: Array[bool] = []
	for pip: TextureRect in pips.get_children():
		lit.append(pip.texture == pips.config.full)
	assert_eq(lit, [true, false, false] as Array[bool])


func test_a_right_click_asks_for_a_throw() -> void:
	add(BombInput.new())
	var asked: Array[Vector2] = []
	listen(Events.bomb_throw_requested, func(at: Vector2) -> void: asked.append(at))
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_RIGHT
	click.position = Vector2(30, 40)
	click.pressed = true
	get_viewport().push_input(click, true)
	assert_eq(asked, [get_viewport().get_canvas_transform().affine_inverse() * Vector2(30, 40)] as Array[Vector2])
