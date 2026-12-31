class_name MineInput
extends Node2D
## Turns a held click or touch into mine requests at the matching world position.

## The key the mouse is stored under, apart from the finger indices.
const MOUSE := -1

## Where each pointer that is held down is on screen.
var _held: Dictionary[int, Vector2] = {}


## Releases and drags are seen first, so that nothing can swallow them.
func _input(event: InputEvent) -> void:
	if _is_emulated(event):
		return
	if event is InputEventMouseButton and not event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_held.erase(MOUSE)
	elif event is InputEventScreenTouch and not event.pressed:
		_held.erase(event.index)
	elif event is InputEventMouseMotion and _held.has(MOUSE):
		_held[MOUSE] = event.position
	elif event is InputEventScreenDrag and _held.has(event.index):
		_held[event.index] = event.position


## Presses are only seen if no button, menu or joystick took them.
func _unhandled_input(event: InputEvent) -> void:
	if _is_emulated(event):
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_hold(MOUSE, event.position)
	elif event is InputEventScreenTouch and event.pressed:
		_hold(event.index, event.position)


## Touches also arrive as emulated mouse events; they are handled as touches.
func _is_emulated(event: InputEvent) -> bool:
	return event is InputEventMouse and event.device == InputEvent.DEVICE_ID_EMULATION


## A release can go missing when the window loses focus.
func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		_held.clear()


## Every frame while held; the pickaxe decides how often that becomes a hit.
func _physics_process(_delta: float) -> void:
	for screen_position: Vector2 in _held.values():
		_request(screen_position)


func _hold(pointer: int, screen_position: Vector2) -> void:
	_held[pointer] = screen_position
	# At once, so that a click shorter than a frame still counts.
	_request(screen_position)


func _request(screen_position: Vector2) -> void:
	Events.mine_requested.emit(get_viewport().get_canvas_transform().affine_inverse() * screen_position)
