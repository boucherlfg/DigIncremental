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


func test_the_body_fits_the_drawing() -> void:
	var sprite := _make_sprite()
	var drawn := sprite.texture.get_image().get_used_rect()
	assert_eq(Vector2(drawn.size), sprite.player_config.size)
	assert_eq(Vector2(drawn.get_center()), sprite.texture.get_size() / 2, "centred")


func test_the_head_eases_toward_where_the_jump_is_going() -> void:
	var sprite := _make_sprite()
	_move(Vector2(0, -5), false)
	_move(Vector2(5, 0), false)
	sprite._physics_process(1.0 / 60.0)
	assert_eq(sprite.rotation > 0.0 and sprite.rotation < PI / 4, true, "not all at once")
	for i in 90:
		sprite._physics_process(1.0 / 60.0)
	assert_eq(absf(sprite.rotation - PI / 2) < 0.01, true, "gets there")


func test_turns_upright_while_bouncing_on_landing() -> void:
	var sprite := _make_sprite()
	_move(Vector2(5, -5), false)
	for i in 30:
		sprite._physics_process(1.0 / 60.0)
	var landed_at := sprite.rotation
	_move(Vector2(5, 0), true)
	sprite._physics_process(sprite.config.bounce_seconds / 2)
	assert_eq(is_equal_approx(sprite.position.y, -sprite.config.bounce_height), true, "top of the hop")
	assert_eq(is_equal_approx(sprite.rotation, landed_at / 2), true, "half turned")
	sprite._physics_process(sprite.config.bounce_seconds / 2)
	assert_eq(sprite.position.length() < 0.01, true, "back down")
	assert_eq(sprite.rotation, 0.0, "upright")


func test_falling_without_a_jump_stays_upright_and_does_not_bounce() -> void:
	var sprite := _make_sprite()
	_move(Vector2(3, 4), false)
	sprite._physics_process(0.1)
	_move(Vector2(3, 4), true)
	sprite._physics_process(sprite.config.bounce_seconds / 2)
	assert_eq(sprite.rotation, 0.0)
	assert_eq(sprite.position, Vector2.ZERO)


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
	await physics_frames(90)
	assert_eq(sprite.rotation, 0.0, "upright again")
