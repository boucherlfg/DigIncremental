class_name TileField
extends TileMapLayer
## The floor's tiles and the damage each one has taken.

@export var config: LevelConfig

var _hits: Dictionary[Vector2i, int] = {}


func _ready() -> void:
	position = config.floor_position
	tile_set = _make_tile_set()
	for x in config.columns:
		for y in config.rows:
			set_cell(Vector2i(x, y), 0, Vector2i.ZERO)
	# Build the collision now so that nothing falls through on the first frame.
	update_internals()
	Events.hit_requested.connect(_on_hit_requested)


func has_tile(cell: Vector2i) -> bool:
	return get_cell_source_id(cell) != -1


func _on_hit_requested(at: Vector2) -> void:
	var cell := local_to_map(to_local(at))
	if not has_tile(cell):
		return
	_hits[cell] = _hits.get(cell, 0) + 1
	if _hits[cell] >= config.hits_per_tile:
		erase_cell(cell)
		_hits.erase(cell)
	Events.tile_hit.emit(cell)


func _make_tile_set() -> TileSet:
	var size := Vector2i(config.tile_size, config.tile_size)
	var tiles := TileSet.new()
	tiles.tile_size = size
	tiles.add_physics_layer()
	var source := TileSetAtlasSource.new()
	source.texture = config.tile_texture
	source.texture_region_size = size
	source.create_tile(Vector2i.ZERO)
	tiles.add_source(source, 0)
	var half := config.tile_size / 2.0
	var data := source.get_tile_data(Vector2i.ZERO, 0)
	data.add_collision_polygon(0)
	data.set_collision_polygon_points(0, 0, PackedVector2Array([
		Vector2(-half, -half), Vector2(half, -half), Vector2(half, half), Vector2(-half, half),
	]))
	return tiles
