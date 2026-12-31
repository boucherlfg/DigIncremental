extends TestCase


func _make_sprite() -> CharacterSprite:
	var sprite := CharacterSprite.new()
	sprite.player_config = load("res://resources/player_config.tres")
	sprite.config = load("res://resources/animation_config.tres")
	add(sprite)
	Events.player_moved.emit(Vector2.ZERO, true)
	return sprite


func test_shows_a_character_the_size_of_its_body() -> void:
	var sprite := _make_sprite()
	assert_eq(sprite.texture.get_size(), sprite.player_config.size)


func test_bobs_while_walking_and_settles_when_still() -> void:
	var sprite := _make_sprite()
	var heights: Array[float] = []
	for step in 10:
		Events.player_moved.emit(Vector2(step + 1, 0), true)
		await physics_frames(1)
		heights.append(sprite.position.y)
	assert_eq(heights.min() < -sprite.config.bob_height / 2, true, "rose")
	assert_eq(heights.max() <= 0.0, true, "never sank")
	Events.player_moved.emit(Vector2(10, 0), true)
	await physics_frames(2)
	assert_eq(sprite.position, Vector2.ZERO)


func test_does_not_bob_when_only_moving_vertically() -> void:
	var sprite := _make_sprite()
	Events.player_moved.emit(Vector2(0, -5), true)
	await physics_frames(3)
	assert_eq(sprite.position, Vector2.ZERO)


func test_darts_toward_a_hit_and_comes_back() -> void:
	var sprite := _make_sprite()
	for target: Vector2 in [Vector2(40, 0), Vector2(-40, 0), Vector2(0, 40)]:
		Events.hit_landed.emit(target)
		await physics_frames(4)
		assert_eq(sprite.position.dot(target.normalized()) > sprite.config.lunge_distance / 2, true, str(target))
		await physics_frames(8)
		assert_eq(sprite.position.length() < 0.01, true, "back")


func test_does_not_bob_in_the_air() -> void:
	var sprite := _make_sprite()
	for step in 6:
		Events.player_moved.emit(Vector2(step + 1, 0), true)
		await physics_frames(1)
	assert_eq(sprite.position != Vector2.ZERO, true, "bobbing on the ground")
	for step in 6:
		Events.player_moved.emit(Vector2(step + 7, -step), false)
		await physics_frames(1)
		assert_eq(sprite.position, Vector2.ZERO, "in the air")
