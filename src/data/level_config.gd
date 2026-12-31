class_name LevelConfig
extends Resource
## Static layout of the level and its tiles.

## Top left corner of the floor.
@export var floor_position: Vector2
@export var columns: int
@export var rows: int
## Width and height of one square tile.
@export var tile_size: int
@export var tile_texture: Texture2D
@export var hits_per_tile: int


func floor_rect() -> Rect2:
	return Rect2(floor_position, Vector2(columns, rows) * tile_size)
