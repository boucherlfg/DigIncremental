extends TestCase

var _config: PipsConfig = load("res://resources/jump_pips.tres")


func _lit(pips: JumpPips) -> Array[bool]:
	var lit: Array[bool] = []
	for pip: TextureRect in pips.get_children():
		lit.append(pip.texture == _config.full)
	return lit


func test_shows_one_pip_a_jump_and_lights_the_unused_ones() -> void:
	var pips := JumpPips.new()
	pips.config = _config
	add(pips)
	Events.jumps_changed.emit(3, 3)
	assert_eq(_lit(pips), [true, true, true] as Array[bool])
	Events.jumps_changed.emit(1, 3)
	assert_eq(_lit(pips), [true, false, false] as Array[bool])


func test_the_player_reports_the_jumps_left() -> void:
	var main: Node = add(load("res://src/main/main.tscn").instantiate())
	var pips: JumpPips = main.get_node("Hud/JumpPips")
	await physics_frames(10)
	assert_eq(_lit(pips), [true] as Array[bool], "the one jump from the ground")
	Events.skill_changed.emit(load("res://resources/skills/air_jump.tres"), true)
	await physics_frames(2)
	assert_eq(_lit(pips), [true, true] as Array[bool], "with an extra jump")
	Events.jump_requested.emit()
	await physics_frames(5)
	assert_eq(_lit(pips), [true, false] as Array[bool], "one used")
	Events.jump_requested.emit()
	await physics_frames(5)
	assert_eq(_lit(pips), [false, false] as Array[bool], "both used")
	await physics_frames(120)
	assert_eq(_lit(pips), [true, true] as Array[bool], "landed")


func test_sits_in_the_bottom_left_above_the_joystick_on_a_touchscreen() -> void:
	var main: Node = add(load("res://src/main/main.tscn").instantiate())
	await physics_frames(10)
	var pips: JumpPips = main.get_node("Hud/JumpPips")
	var bombs: BombPips = main.get_node("Hud/BombPips")
	Events.bombs_changed.emit(2, 2)
	var screen := get_viewport().get_visible_rect()
	pips.place(false)
	bombs.place(false)
	await get_tree().process_frame
	var rect := pips.get_global_rect()
	assert_eq(is_equal_approx(rect.position.x, _config.margin.x), true, str(rect))
	assert_eq(is_equal_approx(rect.end.y, screen.end.y - _config.margin.y), true, str(rect))
	assert_eq(rect.intersects(bombs.get_global_rect()), false, "clear of the bombs")
	pips.place(true)
	bombs.place(true)
	await get_tree().process_frame
	var touch: TouchConfig = load("res://resources/touch_config.tres")
	var stick_top := screen.end.y - touch.joystick_offset.y - touch.joystick_radius
	assert_eq(bombs.get_global_rect().end.y <= stick_top, true, "clear of the joystick")


func test_there_are_five_jumps_at_most() -> void:
	var main: Node = add(load("res://src/main/main.tscn").instantiate())
	var tree: SkillTree = main.get_node("SkillTree")
	(main.get_node("Wallet") as Wallet).money = 100000
	await physics_frames(5)
	# The four extra jumps lie up the four tiers, the last behind Mine Crystal.
	for id: StringName in [&"damage", &"damage_2", &"stone", &"reach", &"jump", &"air_jump", &"multi",
			&"iron", &"jump_2", &"air_jump_2", &"damage_3", &"gold", &"damage_4",
			&"bomb_cooldown", &"bag_3", &"air_jump_3", &"multi_3", &"crystal", &"damage_5",
			&"jump_3", &"air_jump_4"]:
		Events.skill_purchase_requested.emit(id)
	await physics_frames(5)
	assert_eq(tree.is_owned(&"air_jump_4"), true)
	assert_eq(_lit(main.get_node("Hud/JumpPips")).size(), 5)
