class_name CrackLayer
extends TileMapLayer
## Draws cracks over damaged tiles.

@export var config: LevelConfig


func _ready() -> void:
	position = config.floor_position
	tile_set = _make_tile_set()
	Events.tile_damaged.connect(_on_tile_damaged)


## Which crack image a cell shows, or -1 if it is not cracked.
func stage_of(cell: Vector2i) -> int:
	return get_cell_atlas_coords(cell).x


func _on_tile_damaged(cell: Vector2i, damage: float) -> void:
	if damage <= 0.0 or damage >= 1.0:
		erase_cell(cell)
		return
	# Even steps of damage, the last crack showing just before the tile breaks.
	var stages := config.crack_texture.get_width() / config.tile_size
	var stage := ceili(damage * (stages + 1) - 0.001) - 1
	set_cell(cell, 0, Vector2i(clampi(stage, 0, stages - 1), 0))


func _make_tile_set() -> TileSet:
	var size := Vector2i(config.tile_size, config.tile_size)
	var tiles := TileSet.new()
	tiles.tile_size = size
	var source := TileSetAtlasSource.new()
	source.texture = config.crack_texture
	source.texture_region_size = size
	for x in config.crack_texture.get_width() / config.tile_size:
		source.create_tile(Vector2i(x, 0))
	tiles.add_source(source, 0)
	return tiles
