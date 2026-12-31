extends TestCase

var _at := Vector2.ZERO


func _make_sprite() -> JumpTumble:
	var sprite := JumpTumble.new()
	sprite.player_config = load("res://resources/player_config.tres")
	sprite.config = load("res://resources/animation_config.tres")
	add(sprite)
	_at = Vector2.ZERO
	Events.player_moved.emit(_at, true)
	return sprite


func _move(step: Vector2, on_floor: bool) -> void:
	_at += step
	Events.player_moved.emit(_at, on_floor)


func test_shows_a_character_the_size_of_its_body() -> void:
	var sprite := _make_sprite()
	assert_eq(sprite.texture.get_size(), sprite.player_config.size)


func test_the_head_points_where_the_jump_is_going() -> void:
	var sprite := _make_sprite()
	for step: Vector2 in [Vector2(0, -5), Vector2(5, -5), Vector2(5, 0), Vector2(5, 5), Vector2(-5, 5)]:
		_move(step, false)
		var head := Vector2.UP.rotated(sprite.rotation)
		assert_eq(head.is_equal_approx(step.normalized()), true, "%s %s" % [step, head])


func test_falling_without_a_jump_stays_upright() -> void:
	var sprite := _make_sprite()
	_move(Vector2(3, 1), false)
	_move(Vector2(3, 4), false)
	assert_eq(sprite.rotation, 0.0)


func test_bounces_on_landing_and_only_then_turns_upright() -> void:
	var sprite := _make_sprite()
	_move(Vector2(5, -5), false)
	_move(Vector2(5, 5), false)
	var landed_at := sprite.rotation
	_move(Vector2(5, 0), true)
	sprite._physics_process(sprite.config.bounce_seconds / 2)
	assert_eq(is_equal_approx(sprite.position.y, -sprite.config.bounce_height), true, "top of the hop")
	assert_eq(sprite.rotation, landed_at, "still tilted")
	sprite._physics_process(sprite.config.bounce_seconds / 2)
	assert_eq(sprite.position.length() < 0.01, true, "back down")
	sprite._physics_process(0.05)
	assert_eq(sprite.rotation > 0.0 and sprite.rotation < landed_at, true, "turning")
	for i in 60:
		sprite._physics_process(0.05)
	assert_eq(absf(sprite.rotation) < 0.001, true, "upright")


func test_the_main_scene_tumbles_the_picture_but_not_the_body() -> void:
	var main: Node = add(load("res://src/main/main.tscn").instantiate())
	var player: Player = main.get_node("Player")
	var sprite: JumpTumble = main.get_node("Player/Motion/Sprite")
	await physics_frames(10)
	Events.move_requested.emit(1.0)
	Events.jump_requested.emit()
	await physics_frames(10)
	assert_eq(sprite.rotation > 0.1, true, "tilted")
	assert_eq(player.rotation, 0.0)
	Events.move_requested.emit(0.0)
	await physics_frames(120)
	assert_eq(absf(sprite.rotation) < 0.01, true, "upright again")
