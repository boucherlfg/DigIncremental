class_name LevelConfig
extends Resource
## Static layout of the level and its tiles.

## Top left corner of the floor.
@export var floor_position: Vector2
@export var columns: int
@export var rows: int
## How many rows of tiles are laid below the character; more are laid on the way down.
@export var rows_ahead: int
## Width and height of one square tile.
@export var tile_size: int
## A seamless patch of floor, a whole number of tiles in each direction.
@export var tile_texture: Texture2D
## Crack overlays in one row, from lightest to heaviest.
@export var crack_texture: Texture2D
## Laid over one tile to mark it as targeted.
@export var shade_texture: Texture2D
@export var hits_per_tile: int
## What a broken tile drops.
@export var block: BlockType
## Time without being hit for a damaged tile to recover one hit.
@export var heal_seconds: float


func floor_rect() -> Rect2:
	return Rect2(floor_position, Vector2(columns, rows) * tile_size)
