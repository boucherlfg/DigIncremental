class_name TouchConfig
extends Resource
## Static tuning and look of the touch controls.

@export var joystick_base: Texture2D
@export var joystick_knob: Texture2D
## Where the joystick's center sits, measured right and up from the bottom left corner.
@export var joystick_offset: Vector2
## How far the knob can travel from the joystick's center.
@export var joystick_radius: float
## Part of the radius, from 0 to 1, within which the character does not move.
@export var joystick_dead_zone: float
@export var jump_button: Texture2D
## Where the button's center sits, measured left and up from the bottom right corner.
@export var jump_button_offset: Vector2
