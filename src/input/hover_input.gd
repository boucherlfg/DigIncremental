class_name HoverInput
extends Node2D
## Reports where the mouse is, on screen and in the world.

var _screen_position := Vector2.INF


func _input(event: InputEvent) -> void:
	# A touch is not a hover, so the mouse events it emulates are ignored.
	if event is InputEventMouse and event.device != InputEvent.DEVICE_ID_EMULATION:
		_move_to(event.position)


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_MOUSE_EXIT:
		_move_to(Vector2.INF)


func _move_to(screen_position: Vector2) -> void:
	_screen_position = screen_position
	Events.pointer_moved.emit(screen_position)


## Every frame, because the camera moves the world under a still mouse.
func _physics_process(_delta: float) -> void:
	var at := Vector2.INF
	if _screen_position.is_finite():
		at = get_viewport().get_canvas_transform().affine_inverse() * _screen_position
	Events.aim_changed.emit(at)
