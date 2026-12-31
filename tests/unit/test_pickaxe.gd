extends TestCase

var _hits: Array[Vector2] = []


func _make_pickaxe() -> Pickaxe:
	var pickaxe := Pickaxe.new()
	pickaxe.config = load("res://resources/mining_config.tres")
	add(pickaxe)
	listen(Events.hit_requested, func(at: Vector2, _damage: float, _radius: float) -> void: _hits.append(at))
	Events.player_moved.emit(Vector2.ZERO, true)
	return pickaxe


func test_swings_at_the_pointed_spot_only_within_reach() -> void:
	var reach := _make_pickaxe().config.reach
	Events.mine_requested.emit(Vector2(reach + 1, 0))
	Events.mine_requested.emit(Vector2(0, 5))
	Events.mine_requested.emit(Vector2(reach, 0))
	assert_eq(_hits, [Vector2(0, 5), Vector2(reach, 0)] as Array[Vector2])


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
