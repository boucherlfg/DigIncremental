extends TestCase

var _hits: Array[Vector2] = []


func _make_pickaxe() -> Pickaxe:
	var pickaxe := Pickaxe.new()
	pickaxe.config = load("res://resources/mining_config.tres")
	add(pickaxe)
	listen(Events.hit_requested, func(_from: Vector2, to: Vector2) -> void: _hits.append(to))
	Events.player_moved.emit(Vector2.ZERO, true)
	return pickaxe


func test_swings_toward_the_point_as_far_as_the_reach() -> void:
	var pickaxe := _make_pickaxe()
	Events.mine_requested.emit(Vector2(500, 0))
	Events.mine_requested.emit(Vector2(0, 5))
	var reach := pickaxe.config.reach
	assert_eq(_hits, [Vector2(reach, 0), Vector2(0, reach)] as Array[Vector2])


func test_a_landed_hit_blocks_the_next_one_for_a_second() -> void:
	_make_pickaxe()
	Events.mine_requested.emit(Vector2.ZERO)
	Events.hit_landed.emit(Vector2.ZERO)
	await physics_frames(50)
	Events.mine_requested.emit(Vector2.ZERO)
	assert_eq(_hits.size(), 1, "still cooling down")
	await physics_frames(15)
	Events.mine_requested.emit(Vector2.ZERO)
	assert_eq(_hits.size(), 2, "ready again")


func test_a_miss_costs_no_cooldown() -> void:
	_make_pickaxe()
	Events.mine_requested.emit(Vector2.ZERO)
	Events.mine_requested.emit(Vector2.ZERO)
	assert_eq(_hits.size(), 2)
