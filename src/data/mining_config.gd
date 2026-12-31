class_name MiningConfig
extends Resource
## Static tuning of mining.

## Farthest point from the character's centre that can be hit or clicked.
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
## How long the cursor and tiles stay red after a swing is refused.
@export var refused_seconds: float
@export var refused_tint: Color
@export var refused_texture: Texture2D
