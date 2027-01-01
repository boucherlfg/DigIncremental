extends TestCase


func _make_cracks() -> CrackLayer:
	var cracks := CrackLayer.new()
	cracks.config = load("res://resources/level_config.tres")
	add(cracks)
	return cracks


func test_cracks_worsen_with_each_hit_and_vanish_with_the_tile() -> void:
	var cracks := _make_cracks()
	var cell := Vector2i(2, 1)
	assert_eq(cracks.stage_of(cell), -1)
	for hits in [1, 2, 3, 4]:
		Events.tile_damaged.emit(cell, hits / 5.0)
		assert_eq(cracks.stage_of(cell), hits - 1)
	Events.tile_damaged.emit(cell, 1.0)
	assert_eq(cracks.stage_of(cell), -1)
	Events.tile_damaged.emit(cell, 0.2)
	Events.tile_damaged.emit(cell, 0.0)
	assert_eq(cracks.stage_of(cell), -1)
