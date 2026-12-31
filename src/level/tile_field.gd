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
	Events.ray_obstructed.connect(_on_ray_obstructed)
	Events.hit_requested.connect(_on_hit_requested)
	Events.target_requested.connect(_on_target_requested)


func _physics_process(delta: float) -> void:
	for cell: Vector2i in _heal_left.keys():
		_heal_left[cell] -= delta
		if _heal_left[cell] <= 0.0:
			_heal(cell)


func has_tile(cell: Vector2i) -> bool:
	return get_cell_source_id(cell) != -1


## The first tile met going from one global point to another, as
## [cell, point where the ray enters it], or an empty array if there is none.
func first_tile_on_ray(from: Vector2, to: Vector2) -> Array:
	var start := to_local(from)
	var ray := to_local(to) - start
	if ray.is_zero_approx():
		return []
	var cell := local_to_map(start)
	var step := Vector2i(ray.sign())
	# Distances along the ray, as fractions of it, to the next edge on each axis and between edges.
	var next := Vector2(INF, INF)
	var between := Vector2(INF, INF)
	for axis in 2:
		if step[axis] != 0:
			var edge := (cell[axis] + maxi(step[axis], 0)) * config.tile_size
			next[axis] = (edge - start[axis]) / ray[axis]
			between[axis] = config.tile_size / absf(ray[axis])
	var travelled := 0.0
	while travelled <= 1.0:
		if has_tile(cell):
			return [cell, to_global(start + ray * travelled)]
		var axis := 0 if next.x <= next.y else 1
		travelled = next[axis]
		next[axis] += between[axis]
		cell[axis] += step[axis]
	return []


## Ends the ray where it first meets a tile.
func _on_ray_obstructed(ray: AimRay) -> void:
	var found := first_tile_on_ray(ray.start, ray.end)
	if not found.is_empty():
		ray.end = found[1]


func _on_hit_requested(at: Vector2) -> void:
	var cell := _cell_at(at)
	if has_tile(cell):
		_damage(cell)
		Events.hit_landed.emit(at)


func _on_target_requested(at: Vector2) -> void:
	var cells: Array[Vector2i] = []
	if at.is_finite() and has_tile(_cell_at(at)):
		cells.append(_cell_at(at))
	Events.cells_targeted.emit(cells)


func _cell_at(at: Vector2) -> Vector2i:
	return local_to_map(to_local(at))


func _damage(cell: Vector2i) -> void:
	var hits: int = _hits.get(cell, 0) + 1
	if hits >= config.hits_per_tile:
		erase_cell(cell)
		_hits.erase(cell)
		_heal_left.erase(cell)
		Events.block_mined.emit(config.block)
		Events.tile_broken.emit(to_global(map_to_local(cell)), config.block)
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
