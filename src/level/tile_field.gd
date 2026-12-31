class_name TileField
extends TileMapLayer
## The floor's tiles and the damage each one has taken.

@export var config: LevelConfig

var _hits: Dictionary[Vector2i, int] = {}
## Time until each damaged tile next recovers a hit.
var _heal_left: Dictionary[Vector2i, float] = {}
var _patch_size: Vector2i


func _ready() -> void:
	position = config.floor_position
	tile_set = _make_tile_set()
	for x in config.columns:
		for y in config.rows:
			set_cell(Vector2i(x, y), 0, Vector2i(x % _patch_size.x, y % _patch_size.y))
	# Build the collision now so that nothing falls through on the first frame.
	update_internals()
	Events.hit_requested.connect(_on_hit_requested)
	Events.target_requested.connect(_on_target_requested)


func _physics_process(delta: float) -> void:
	for cell: Vector2i in _heal_left.keys():
		_heal_left[cell] -= delta
		if _heal_left[cell] <= 0.0:
			_heal(cell)


func has_tile(cell: Vector2i) -> bool:
	return get_cell_source_id(cell) != -1


## The tiles that a circle, given in global coordinates, overlaps.
func cells_in_circle(center: Vector2, radius: float) -> Array[Vector2i]:
	var local := to_local(center)
	var reach := Vector2(radius, radius)
	var first := local_to_map(local - reach)
	var last := local_to_map(local + reach)
	var cells: Array[Vector2i] = []
	for x in range(first.x, last.x + 1):
		for y in range(first.y, last.y + 1):
			var cell := Vector2i(x, y)
			var corner := Vector2(cell * config.tile_size)
			var nearest := local.clamp(corner, corner + Vector2(tile_set.tile_size))
			if has_tile(cell) and local.distance_to(nearest) < radius:
				cells.append(cell)
	return cells


func _on_hit_requested(at: Vector2, radius: float) -> void:
	var cells := cells_in_circle(at, radius)
	for cell in cells:
		_damage(cell)
	if not cells.is_empty():
		Events.hit_landed.emit(at)


func _on_target_requested(at: Vector2, radius: float) -> void:
	Events.cells_targeted.emit(cells_in_circle(at, radius))


func _damage(cell: Vector2i) -> void:
	var hits: int = _hits.get(cell, 0) + 1
	if hits >= config.hits_per_tile:
		erase_cell(cell)
		_hits.erase(cell)
		_heal_left.erase(cell)
	else:
		_hits[cell] = hits
		_heal_left[cell] = config.heal_seconds
	Events.tile_damaged.emit(cell, hits)


func _heal(cell: Vector2i) -> void:
	_hits[cell] -= 1
	var hits := _hits[cell]
	if hits == 0:
		_hits.erase(cell)
		_heal_left.erase(cell)
	else:
		_heal_left[cell] += config.heal_seconds
	Events.tile_damaged.emit(cell, hits)


func _make_tile_set() -> TileSet:
	var size := Vector2i(config.tile_size, config.tile_size)
	var tiles := TileSet.new()
	tiles.tile_size = size
	tiles.add_physics_layer()
	var source := TileSetAtlasSource.new()
	source.texture = config.tile_texture
	source.texture_region_size = size
	tiles.add_source(source, 0)
	_patch_size = Vector2i(config.tile_texture.get_size()) / config.tile_size
	var half := config.tile_size / 2.0
	var square := PackedVector2Array([
		Vector2(-half, -half), Vector2(half, -half), Vector2(half, half), Vector2(-half, half),
	])
	for x in _patch_size.x:
		for y in _patch_size.y:
			source.create_tile(Vector2i(x, y))
			var data := source.get_tile_data(Vector2i(x, y), 0)
			data.add_collision_polygon(0)
			data.set_collision_polygon_points(0, 0, square)
	return tiles
