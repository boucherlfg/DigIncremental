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
	Events.skill_changed.emit(load("res://resources/skills/air_jump.tres"), 1)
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


func test_sits_in_the_top_right_under_the_full_screen_button() -> void:
	var main: Node = add(load("res://src/main/main.tscn").instantiate())
	await physics_frames(10)
	var pips: JumpPips = main.get_node("Hud/JumpPips")
	var screen := get_viewport().get_visible_rect()
	var full: Control = main.get_node("Hud/FullscreenButton")
	assert_eq(is_equal_approx(pips.get_global_rect().end.x, screen.end.x - _config.margin.x), true, str(pips.get_global_rect()))
	assert_eq(pips.get_global_rect().intersects(full.get_global_rect()), false)


func test_there_are_five_jumps_at_most() -> void:
	var main: Node = add(load("res://src/main/main.tscn").instantiate())
	var tree: SkillTree = main.get_node("SkillTree")
	(main.get_node("Wallet") as Wallet).money = 100000
	await physics_frames(5)
	# Jump opens behind Mine Stone, and Extra jump behind Mine Iron.
	for id: StringName in [&"damage", &"damage", &"damage", &"stone", &"jump", &"jump",
			&"bag", &"bag", &"bag", &"iron"]:
		Events.skill_purchase_requested.emit(id)
	for i in 10:
		Events.skill_purchase_requested.emit(&"air_jump")
	await physics_frames(5)
	assert_eq(tree.level_of(&"air_jump"), 4)
	assert_eq(_lit(main.get_node("Hud/JumpPips")).size(), 5)
