extends TestCase

var _config: DashConfig = load("res://resources/dash_config.tres")


func _skill(id: String) -> SkillData:
	return load("res://resources/skills/%s.tres" % id)


func _make_dasher() -> Dasher:
	var dasher := Dasher.new()
	dasher.config = _config
	add(dasher)
	# Time is stepped by hand below.
	dasher.set_physics_process(false)
	Events.player_moved.emit(Vector2(100, 100), true)
	Events.aim_changed.emit(Vector2(100, 50))
	return dasher


func _watch() -> Array[Vector2]:
	var dashes: Array[Vector2] = []
	listen(Events.dash_started, func(velocity: Vector2, _seconds: float) -> void: dashes.append(velocity))
	return dashes


func test_there_is_no_dash_until_it_is_bought() -> void:
	_make_dasher()
	var dashes := _watch()
	Events.dash_requested.emit()
	assert_eq(dashes.size(), 0)


func test_dashes_toward_the_mouse() -> void:
	var dasher := _make_dasher()
	var dashes := _watch()
	Events.skill_changed.emit(_skill("dash"), 1)
	Events.dash_requested.emit()
	assert_eq(dashes, [Vector2.UP * _config.distance / _config.seconds] as Array[Vector2])
	Events.aim_changed.emit(Vector2.INF)
	dasher._physics_process(5.0)
	Events.dash_requested.emit()
	assert_eq(dashes.size(), 1, "no mouse to go to")


func test_each_level_is_one_more_dash_and_each_comes_back_after_the_cooldown() -> void:
	var dasher := _make_dasher()
	var dashes := _watch()
	Events.skill_changed.emit(_skill("dash"), 2)
	Events.dash_requested.emit()
	Events.dash_requested.emit()
	assert_eq(dashes.size(), 1, "not while dashing")
	dasher._physics_process(0.2)
	Events.dash_requested.emit()
	dasher._physics_process(0.2)
	Events.dash_requested.emit()
	assert_eq(dashes.size(), 2, "both used")
	assert_eq(_config.cooldown, 5.0)
	dasher._physics_process(4.65)
	assert_eq(dasher.ready_dashes(), 1, "the first is back")
	dasher._physics_process(0.3)
	assert_eq(dasher.ready_dashes(), 2)


func test_cooldown_and_distance_skills() -> void:
	var dasher := _make_dasher()
	Events.skill_changed.emit(_skill("dash_cooldown"), 5)
	Events.skill_changed.emit(_skill("dash_distance"), 5)
	assert_eq(is_equal_approx(dasher.cooldown(), 4.25), true, str(dasher.cooldown()))
	assert_eq(dasher.distance(), 108.0)


func test_the_character_flies_the_distance_without_falling() -> void:
	var main: Node = add(load("res://src/main/main.tscn").instantiate())
	var player: Player = main.get_node("Player")
	await physics_frames(10)
	var ground := player.position
	Events.dash_started.emit(Vector2.UP * _config.distance / _config.seconds, _config.seconds)
	var highest := ground.y
	for frame in 30:
		await physics_frames(1)
		highest = minf(highest, player.position.y)
	assert_eq(absf(ground.y - highest - _config.distance) < 6.0, true, "rose %s" % (ground.y - highest))
	await physics_frames(60)
	assert_eq(absf(player.position.y - ground.y) < 1.0, true, "came back down")


func test_shift_asks_for_a_dash() -> void:
	add(PlayerInput.new())
	var asked: Array[bool] = []
	listen(Events.dash_requested, func() -> void: asked.append(true))
	var shift := InputEventKey.new()
	shift.physical_keycode = KEY_SHIFT
	assert_eq(InputMap.event_is_action(shift, "dash"), true)
	Input.action_press("dash")
	await physics_frames(2)
	Input.action_release("dash")
	assert_eq(asked.size(), 1)
