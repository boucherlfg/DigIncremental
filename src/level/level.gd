class_name Level
extends StaticBody2D
## Builds the solid boundaries of the level: the floor and an invisible wall at each end.

@export var config: LevelConfig


func _ready() -> void:
	var floor_rect := config.floor_rect
	_add_collision(floor_rect.get_center(), floor_rect.size)
	_add_wall(floor_rect.position.x, Vector2.RIGHT)
	_add_wall(floor_rect.end.x, Vector2.LEFT)

	var visual := ColorRect.new()
	visual.position = floor_rect.position
	visual.size = floor_rect.size
	visual.color = config.floor_color
	add_child(visual)


func _add_collision(center: Vector2, size: Vector2) -> void:
	var shape := RectangleShape2D.new()
	shape.size = size
	var collision := CollisionShape2D.new()
	collision.shape = shape
	collision.position = center
	add_child(collision)


func _add_wall(x: float, inward: Vector2) -> void:
	var boundary := WorldBoundaryShape2D.new()
	boundary.normal = inward
	var collision := CollisionShape2D.new()
	collision.shape = boundary
	collision.position = Vector2(x, 0)
	add_child(collision)
