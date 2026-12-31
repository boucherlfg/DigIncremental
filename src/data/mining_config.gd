class_name MiningConfig
extends Resource
## Static tuning of mining.

## Length of the ray from the character's centre: the farthest tile that can be hit.
@export var reach: float
## Seconds between two hits.
@export var hit_cooldown: float
## Diameter of the circle shown as the cursor and where a hit lands.
@export var hit_diameter: float
@export var hit_texture: Texture2D
## How long the circle stays visible after a hit.
@export var flash_seconds: float
## The mouse cursor: a ring, and the disc that fills it as the cooldown runs out.
@export var cursor_ring: Texture2D
@export var cursor_fill: Texture2D
