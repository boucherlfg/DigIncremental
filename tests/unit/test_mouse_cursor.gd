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


func test_is_small_over_the_menu_whatever_the_radius() -> void:
	var cursor := MouseCursor.new()
	cursor.config = load("res://resources/mining_config.tres")
	add(cursor)
	var radius: SkillData = load("res://resources/skills/radius.tres")
	Events.skill_changed.emit(radius, 3)
	var wide := cursor.size.x * cursor.scale.x
	Events.shop_visibility_changed.emit(true)
	assert_eq(is_equal_approx(cursor.size.x * cursor.scale.x, cursor.config.hit_diameter), true, "small")
	# Buying more in the menu does not grow it there.
	Events.skill_changed.emit(radius, 4)
	assert_eq(is_equal_approx(cursor.size.x * cursor.scale.x, cursor.config.hit_diameter), true, "still small")
	Events.shop_visibility_changed.emit(false)
	assert_eq(cursor.size.x * cursor.scale.x > wide, true, "back, and bigger")


func test_grows_three_pixels_of_radius_a_level_and_is_drawn_smooth() -> void:
	var cursor := _make_cursor()
	var radius: SkillData = load("res://resources/skills/radius.tres")
	Events.skill_changed.emit(radius, 5)
	assert_eq(is_equal_approx(cursor.size.x * cursor.scale.x, 30.0), true)
	assert_eq(cursor.texture_filter, CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS)
	var image := cursor.texture_under.get_image()
	assert_eq(image.has_mipmaps(), true)
	assert_eq(image.get_width() >= 90, true, "enough pixels for the biggest circle")
