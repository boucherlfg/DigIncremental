class_name BombInput
extends Node2D
## Turns a right click into a request to throw a bomb at that point of the world.


## Only seen if no button or menu took it.
func _unhandled_input(event: InputEvent) -> void:
	var clicked: bool = event is InputEventMouseButton and event.pressed \
		and event.button_index == MOUSE_BUTTON_RIGHT
	if clicked:
		var at: Vector2 = get_viewport().get_canvas_transform().affine_inverse() * event.position
		Events.bomb_throw_requested.emit(at)
