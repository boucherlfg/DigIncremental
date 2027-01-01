class_name SaleBurstConfig
extends Resource
## Static tuning of the coins that burst from the carried block when one sells.

@export var coin: Texture2D
@export var count: int
## Launch speed of a coin, in pixels per second.
@export var speed: float
@export var gravity: float
@export var seconds: float
## Where on screen the block being sold is shown: the middle of its slot.
@export var position: Vector2
