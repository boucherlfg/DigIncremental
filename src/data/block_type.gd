class_name BlockType
extends Resource
## Static definition of a kind of block that can be mined, carried and sold.

@export var id: StringName
@export var display_name: String
@export var icon: Texture2D
@export var price: int
## The row, counted from the surface, where this ore is most common. Unused for
## the first block, which is the ground around the ores.
@export var peak_depth: int
## How likely a clump of it is at that row, from 0 to 1.
@export var abundance: float
## Damage it takes to break.
@export var hits: float
## How long it takes to sell one, before upgrades.
@export var sell_seconds: float
## A seamless patch of this block, a whole number of tiles in each direction.
@export var tile_texture: Texture2D
@export var debris_texture: Texture2D
## The skill that must be bought before this can be mined, or empty for none.
@export var unlock: StringName
