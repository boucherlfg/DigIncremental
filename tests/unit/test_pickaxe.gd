extends TestCase

var _hits: Array[Vector2] = []


func _make_pickaxe() -> Pickaxe:
	var pickaxe := Pickaxe.new()
	pickaxe.config = load("res://resources/mining_config.tres")
	add(pickaxe)
	listen(Events.hit_requested, func(at: Vector2, _damage: float) -> void: _hits.append(at))
	Events.player_moved.emit(Vector2.ZERO, true)
	return pickaxe


func test_swings_at_the_pointed_spot_only_within_reach() -> void:
	var reach := _make_pickaxe().config.reach
	Events.mine_requested.emit(Vector2(reach + 1, 0))
	Events.mine_requested.emit(Vector2(0, 5))
	Events.mine_requested.emit(Vector2(reach, 0))
	assert_eq(_hits, [Vector2(0, 5), Vector2(reach, 0)] as Array[Vector2])


func test_every_request_swings_with_no_wait_between() -> void:
	_make_pickaxe()
	for i in 3:
		Events.mine_requested.emit(Vector2.ZERO)
		Events.hit_landed.emit(Vector2.ZERO)
	assert_eq(_hits.size(), 3)
