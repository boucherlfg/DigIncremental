extends TestCase


func test_circle_flashes_where_a_hit_lands() -> void:
	var flash := HitFlash.new()
	flash.config = load("res://resources/mining_config.tres")
	add(flash)
	assert_eq(flash.visible, false)
	Events.hit_landed.emit(Vector2(30, 40))
	assert_eq(flash.visible, true)
	assert_eq(flash.position, Vector2(30, 40))
	assert_eq(flash.texture.get_width() * flash.scale.x, flash.config.hit_diameter)
	await get_tree().create_timer(flash.config.flash_seconds + 0.1).timeout
	assert_eq(flash.visible, false)
