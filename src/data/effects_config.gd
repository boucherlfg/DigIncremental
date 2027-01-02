class_name EffectsConfig
extends Resource
## Static tuning of the effects played when a tile is struck or breaks.

@export var debris_count: int
## Launch speed of a chunk, in pixels per second.
@export var debris_speed: float
@export var debris_gravity: float
@export var debris_seconds: float
## The few smaller bits that fly off at every swing that leaves a tile standing.
@export var chip_count: int
@export var chip_speed: float
@export var chip_seconds: float
## Size of a chip, as a part of a chunk's.
@export var chip_scale: float
## Time for the collected block to reach the inventory button.
@export var flight_seconds: float
## Size of the collected block on arrival, as a fraction of its starting size.
@export var flight_end_scale: float
