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
## Crack overlays in one row, from lightest to heaviest.
@export var crack_texture: Texture2D
## Laid over one tile to mark it as targeted.
@export var shade_texture: Texture2D
## Every kind of block, the shallowest first.
@export var blocks: Array[BlockType]
## Where the ores lie: the same number gives the same ground.
@export var ore_seed: int
## Width in tiles of the squares that each hold at most one clump of each ore.
@export var clump_spacing: int
## In tiles.
@export var clump_radius: float
## The width of an ore's bell curve, as a part of its peak depth.
@export var ore_spread: float
## How many of those widths from its peak an ore is still found.
@export var ore_reach: float
## Time without being hit for a damaged tile to recover one hit.
@export var heal_seconds: float


func floor_rect() -> Rect2:
	return Rect2(floor_position, Vector2(columns, rows) * tile_size)
