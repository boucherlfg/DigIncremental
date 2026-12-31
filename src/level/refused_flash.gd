class_name RefusedFlash
extends TileMapLayer
## Briefly reddens the tiles that could not be mined.

@export var level: LevelConfig
@export var config: MiningConfig

var _time_left: float = 0.0


func _ready() -> void:
	position = level.floor_position
	tile_set = _make_tile_set()
	Events.cells_refused.connect(_on_cells_refused)


func _process(delta: float) -> void:
	if _time_left <= 0.0:
		return
	_time_left -= delta
	if _time_left <= 0.0:
		clear()


func _on_cells_refused(cells: Array[Vector2i]) -> void:
	clear()
	for cell in cells:
		set_cell(cell, 0, Vector2i.ZERO)
	_time_left = config.refused_seconds


func _make_tile_set() -> TileSet:
	var size := Vector2i(level.tile_size, level.tile_size)
	var tiles := TileSet.new()
	tiles.tile_size = size
	var source := TileSetAtlasSource.new()
	source.texture = config.refused_texture
	source.texture_region_size = size
	source.create_tile(Vector2i.ZERO)
	tiles.add_source(source, 0)
	return tiles
