extends TestCase

var _pips: PipsConfig = load("res://resources/dash_pips.tres")
var _trail: AfterimageConfig = load("res://resources/afterimage_config.tres")


func _lit(row: DashPips) -> Array[bool]:
	var lit: Array[bool] = []
	for pip: TextureRect in row.get_children():
		if pip.visible:
			lit.append(pip.texture == _pips.full)
	return lit


func test_the_pips_follow_the_dashes_bought_and_ready() -> void:
	var main: Node = add(load("res://src/main/main.tscn").instantiate())
	var row: DashPips = main.get_node("Hud/DashPips")
	await physics_frames(5)
	assert_eq(_lit(row), [] as Array[bool], "none before buying")
	Events.skill_changed.emit(load("res://resources/skills/dash.tres"), 2)
	assert_eq(_lit(row), [true, true] as Array[bool])
	Events.aim_changed.emit((main.get_node("Player") as Player).position + Vector2(0, -50))
	(main.get_node("Dasher") as Dasher)._on_dash_requested()
	assert_eq(_lit(row), [true, false] as Array[bool], "one used")
	await get_tree().create_timer(5.3).timeout
	assert_eq(_lit(row), [true, true] as Array[bool], "back")
	var jumps: Control = main.get_node("Hud/JumpPips")
	assert_eq(row.get_global_rect().intersects(jumps.get_global_rect()), false)
	assert_eq(row.get_global_rect().position.y >= jumps.get_global_rect().end.y, true, "under the jumps")


func _make_trail() -> Afterimages:
	var trail := Afterimages.new()
	trail.config = _trail
	add(trail)
	# Time is stepped by hand below.
	trail.set_physics_process(false)
	return trail


func test_a_dash_leaves_copies_along_the_way_that_fade_away() -> void:
	var trail := _make_trail()
	Events.player_moved.emit(Vector2(10, 20), true)
	Events.dash_started.emit(Vector2(320, 0), 0.15)
	assert_eq(trail.get_child_count(), 1, "where it set off")
	Events.player_moved.emit(Vector2(30, 20), true)
	trail._physics_process(_trail.interval)
	assert_eq(trail.get_child_count(), 2)
	assert_eq((trail.get_child(1) as Sprite2D).position, Vector2(30, 20))
	assert_eq((trail.get_child(0) as Sprite2D).modulate.a < _trail.tint.a, true, "fading")
	for i in 30:
		trail._physics_process(_trail.interval)
	assert_eq(trail.get_child_count(), 0, "all gone, and no more once the dash ends")
