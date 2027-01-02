class_name MiningConfig
extends Resource
## Static tuning of mining.

## Farthest point from the character's centre that can be hit or clicked.
@export var reach: float
## Diameter of the circle flashed where a hit lands.
@export var hit_diameter: float
@export var hit_texture: Texture2D
## How long the circle stays visible after a hit.
@export var flash_seconds: float
## How many times the damage a lucky swing does.
@export var lucky_factor: float
## How long the tiles stay red after a swing is refused.
@export var refused_seconds: float
@export var refused_texture: Texture2D
