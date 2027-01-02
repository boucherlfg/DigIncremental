class_name BombConfig
extends Resource
## Static tuning and look of the bombs. Upgrades add to the radius and damage, and
## take time off the cooldown.

## In tiles.
@export var radius: float
@export var damage: float
## Time for one used bomb to come back.
@export var cooldown: float
## However many upgrades, a bomb never comes back faster than this.
@export var min_cooldown: float
## Time from the throw to the blast.
@export var fuse_seconds: float
@export var throw_speed: float
@export var gravity: float
## How much of its speed a bomb keeps when it bounces.
@export var bounce: float
@export var size: float
@export var sprite: Texture2D
@export var blast: Texture2D
@export var blast_seconds: float
## The icon and text of the count of bombs ready.
@export var icon: Texture2D
@export var count_format: String
## Where the count sits, measured left and down from the top right corner.
@export var count_margin: Vector2
@export var button: Texture2D
## Where the touch button's center sits, measured left and up from the bottom right corner.
@export var button_offset: Vector2
