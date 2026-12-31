extends TestCase

var _at := Vector2.ZERO


func _make_sprite() -> LandingBounce:
	var sprite := LandingBounce.new()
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


func test_stays_upright_and_bounces_on_landing_from_a_jump() -> void:
	var sprite := _make_sprite()
	_move(Vector2(5, -5), false)
	_move(Vector2(5, 5), false)
	assert_eq(sprite.rotation, 0.0, "never turns")
	_move(Vector2(5, 0), true)
	sprite._physics_process(sprite.config.bounce_seconds / 2)
	assert_eq(is_equal_approx(sprite.position.y, -sprite.config.bounce_height), true, "top of the hop")
	sprite._physics_process(sprite.config.bounce_seconds / 2)
	assert_eq(sprite.position.length() < 0.01, true, "back down")


func test_falling_without_a_jump_does_not_bounce() -> void:
	var sprite := _make_sprite()
	_move(Vector2(3, 4), false)
	_move(Vector2(3, 4), true)
	sprite._physics_process(sprite.config.bounce_seconds / 2)
	assert_eq(sprite.position, Vector2.ZERO)
