class_name PipsConfig
extends Resource
## Static look and placement of one row of pips.

@export var full: Texture2D
@export var empty: Texture2D
## Gap from the left edge of the screen, and from its bottom.
@export var margin: Vector2
@export var pip_size: Vector2
@export var gap: int
## How much higher the row sits on a touchscreen, to stay clear of the joystick.
@export var touch_lift: float
