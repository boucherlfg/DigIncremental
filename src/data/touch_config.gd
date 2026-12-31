class_name TouchConfig
extends Resource
## Static tuning and look of the touch controls.

@export var joystick_base: Texture2D
@export var joystick_knob: Texture2D
## How far the knob can travel from where the thumb landed.
@export var joystick_radius: float
## Part of the radius, from 0 to 1, within which the miner does not move.
@export var joystick_dead_zone: float
@export var jump_button: Texture2D
@export var jump_button_center: Vector2
