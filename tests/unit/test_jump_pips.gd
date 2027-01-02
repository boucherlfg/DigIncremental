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
	# The four extra jumps lie behind Bag, Cooldown, Mine Stone and Mine Iron.
	for id: StringName in [&"damage", &"damage", &"damage", &"stone", &"speed", &"speed",
			&"bag", &"bag", &"bag", &"iron"]:
		Events.skill_purchase_requested.emit(id)
	var nodes: Array[StringName] = [&"air_jump", &"air_jump_2", &"air_jump_3", &"air_jump_4"]
	for i in 3:
		for id in nodes:
			Events.skill_purchase_requested.emit(id)
	await physics_frames(5)
	for id in nodes:
		assert_eq(tree.level_of(id), 1, "bought once: %s" % id)
	assert_eq(_lit(main.get_node("Hud/JumpPips")).size(), 5)


func test_each_extra_jump_node_has_its_own_place_and_price() -> void:
	var found: Array = []
	for file: String in ["air_jump", "air_jump_2", "air_jump_3", "air_jump_4"]:
		var skill: SkillData = load("res://resources/skills/%s.tres" % file)
		found.append([skill.parent, skill.cost_of(0)])
	assert_eq(found, [[&"bag", 20], [&"speed", 52], [&"stone", 120], [&"iron", 600]])
