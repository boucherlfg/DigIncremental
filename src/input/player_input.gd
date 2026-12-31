class_name PlayerInput
extends Node
## Turns input actions into events.

var _direction: float = 0.0


func _physics_process(_delta: float) -> void:
	var direction := Input.get_axis("move_left", "move_right")
	if direction != _direction:
		_direction = direction
		Events.move_requested.emit(direction)
	if Input.is_action_just_pressed("jump"):
		Events.jump_requested.emit()
	if Input.is_action_just_pressed("dash"):
		Events.dash_requested.emit()
