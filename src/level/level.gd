class_name Level
extends StaticBody2D
## The unbreakable boundaries of the level: a wall at each end and the bottom.

@export var config: LevelConfig


func _ready() -> void:
	var floor_rect := config.floor_rect()
	_add_boundary(Vector2(floor_rect.position.x, 0), Vector2.RIGHT)
	_add_boundary(Vector2(floor_rect.end.x, 0), Vector2.LEFT)
	_add_boundary(Vector2(0, floor_rect.end.y), Vector2.UP)


func _add_boundary(at: Vector2, inward: Vector2) -> void:
	var boundary := WorldBoundaryShape2D.new()
	boundary.normal = inward
	var collision := CollisionShape2D.new()
	collision.shape = boundary
	collision.position = at
	add_child(collision)
