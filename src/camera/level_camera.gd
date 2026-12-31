class_name LevelCamera
extends Camera2D
## A camera that never shows past the sides or the bottom of the level.

@export var config: LevelConfig


func _ready() -> void:
	var level := config.floor_rect()
	limit_left = int(level.position.x)
	limit_right = int(level.end.x)
	limit_bottom = int(level.end.y)
