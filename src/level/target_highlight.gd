class_name TargetHighlight
extends TileMapLayer
## Shades the tiles that a click would damage.

@export var config: LevelConfig


func _ready() -> void:
	position = config.floor_position
	tile_set = _make_tile_set()
	Events.cells_targeted.connect(_on_cells_targeted)


func _on_cells_targeted(cells: Array[Vector2i]) -> void:
	clear()
	for cell in cells:
		set_cell(cell, 0, Vector2i.ZERO)


func _make_tile_set() -> TileSet:
	var size := Vector2i(config.tile_size, config.tile_size)
	var tiles := TileSet.new()
	tiles.tile_size = size
	var source := TileSetAtlasSource.new()
	source.texture = config.shade_texture
	source.texture_region_size = size
	source.create_tile(Vector2i.ZERO)
	tiles.add_source(source, 0)
	return tiles
