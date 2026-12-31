class_name AnimationConfig
extends Resource
## Static tuning of the character's animations.

## How high the character rises on each step, in pixels.
@export var bob_height: float
@export var bobs_per_second: float
## How far the character darts toward a hit, in pixels.
@export var lunge_distance: float
## Time to dart out and back.
@export var lunge_seconds: float
## Height and length of the hop when landing from a jump.
@export var bounce_height: float
@export var bounce_seconds: float
## How quickly the head swings toward the flight direction; higher is faster.
@export var follow_speed: float
