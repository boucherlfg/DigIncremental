extends TestCase

var _config: PuffConfig = load("res://resources/puff_config.tres")


func test_a_cloud_grows_fades_and_goes() -> void:
	var puff := JumpPuff.new()
	puff.config = _config
	add(puff)
	puff.set_process(false)
	Events.air_jumped.emit(Vector2(50, 60))
	var cloud: Sprite2D = puff.get_child(0)
	assert_eq(cloud.position, Vector2(50, 60))
	puff._process(_config.seconds / 2)
	assert_eq(cloud.scale.x > 1.0 and cloud.modulate.a < 1.0, true, "growing and fading")
	puff._process(_config.seconds)
	assert_eq(puff.get_child_count(), 0)


func test_only_a_jump_made_in_the_air_puffs() -> void:
	var main: Node = add(load("res://src/main/main.tscn").instantiate())
	var player: Player = main.get_node("Player")
	var feet: Array[Vector2] = []
	listen(Events.air_jumped, func(at: Vector2) -> void: feet.append(at))
	await physics_frames(10)
	Events.skill_changed.emit(load("res://resources/skills/air_jump.tres"), true)
	await physics_frames(2)
	Events.jump_requested.emit()
	await physics_frames(10)
	assert_eq(feet.size(), 0, "from the ground")
	Events.jump_requested.emit()
	await physics_frames(2)
	assert_eq(feet.size(), 1, "in the air")
	assert_eq(absf(feet[0].y - player.global_position.y - player.config.size.y / 2) < 12.0, true, "under them")
