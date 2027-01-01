class_name AfterimageConfig
extends Resource
## Static look of the trail a dash leaves.

## The picture copied along the way.
@export var sprite: Texture2D
## Colour of a fresh copy; it fades to nothing from there.
@export var tint: Color
## Time between two copies.
@export var interval: float
## How long a copy takes to fade away.
@export var fade_seconds: float
