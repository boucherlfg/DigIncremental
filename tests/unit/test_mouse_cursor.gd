extends TestCase


func _make_cursor() -> MouseCursor:
	var cursor := MouseCursor.new()
	cursor.config = load("res://resources/mining_config.tres")
	add(cursor)
	return cursor


func test_is_a_hit_sized_circle_centred_on_the_mouse() -> void:
	var cursor := _make_cursor()
	assert_eq(cursor.visible, false)
	Events.pointer_moved.emit(Vector2(100, 80))
	assert_eq(cursor.visible, true)
	assert_eq(cursor.size * cursor.scale, Vector2.ONE * cursor.config.hit_diameter)
	assert_eq(cursor.position + cursor.size * cursor.scale / 2, Vector2(100, 80))
	Events.pointer_moved.emit(Vector2.INF)
	assert_eq(cursor.visible, false)


func test_fills_with_the_cooldown() -> void:
	var cursor := _make_cursor()
	var pickaxe := Pickaxe.new()
	pickaxe.config = cursor.config
	add(pickaxe)
	assert_eq(cursor.value, 1.0)
	Events.hit_landed.emit(Vector2.ZERO)
	assert_eq(cursor.value, 0.0)
	await physics_frames(30)
	assert_eq(cursor.value > 0.3 and cursor.value < 0.7, true, "half way: %s" % cursor.value)
	await physics_frames(40)
	assert_eq(cursor.value, 1.0)
