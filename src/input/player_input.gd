class_name PlayerInput
extends Node
## Turns input actions into events.

var _direction: float = 0.0


func _physics_process(_delta: float) -> void:
	var direction := Input.get_axis("move_left", "move_right")
	if direction != _direction:
		_direction = direction
		Events.move_requested.emit(direction)
