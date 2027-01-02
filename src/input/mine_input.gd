class_name MineInput
extends Node2D
## Turns each click or tap into one mine request at the matching world position.


## Presses are only seen if no button, menu or joystick took them.
func _unhandled_input(event: InputEvent) -> void:
	if _is_emulated(event):
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_request(event.position)
	elif event is InputEventScreenTouch and event.pressed:
		_request(event.position)


## Touches also arrive as emulated mouse events; they are handled as touches.
func _is_emulated(event: InputEvent) -> bool:
	return event is InputEventMouse and event.device == InputEvent.DEVICE_ID_EMULATION


func _request(screen_position: Vector2) -> void:
	Events.mine_requested.emit(get_viewport().get_canvas_transform().affine_inverse() * screen_position)
