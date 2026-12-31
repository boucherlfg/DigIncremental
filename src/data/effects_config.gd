class_name EffectsConfig
extends Resource
## Static tuning of the effects played when a tile breaks.

@export var debris_texture: Texture2D
@export var debris_count: int
## Launch speed of a chunk, in pixels per second.
@export var debris_speed: float
@export var debris_gravity: float
@export var debris_seconds: float
## Time for the collected block to reach the inventory button.
@export var flight_seconds: float
## Size of the collected block on arrival, as a fraction of its starting size.
@export var flight_end_scale: float
