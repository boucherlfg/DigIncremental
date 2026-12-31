class_name MineInput
extends Node2D
## Turns a held click or touch into mine requests at the matching world position.

## The key the mouse is stored under, apart from the finger indices.
const MOUSE := -1

## Where each pointer that is held down is on screen.
var _held: Dictionary[int, Vector2] = {}


func _input(event: InputEvent) -> void:
	# Touches also arrive as emulated mouse events; they are handled as touches.
	if event is InputEventMouse and event.device == InputEvent.DEVICE_ID_EMULATION:
		return
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			_set_held(MOUSE, event.position, event.pressed)
	elif event is InputEventMouseMotion:
		if _held.has(MOUSE):
			_held[MOUSE] = event.position
	elif event is InputEventScreenTouch:
		_set_held(event.index, event.position, event.pressed)
	elif event is InputEventScreenDrag and _held.has(event.index):
		_held[event.index] = event.position


## A release can go missing when the window loses focus.
func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		_held.clear()


## Every frame while held; the pickaxe decides how often that becomes a hit.
func _physics_process(_delta: float) -> void:
	for screen_position: Vector2 in _held.values():
		_request(screen_position)


func _set_held(pointer: int, screen_position: Vector2, pressed: bool) -> void:
	if pressed:
		_held[pointer] = screen_position
		# At once, so that a click shorter than a frame still counts.
		_request(screen_position)
	else:
		_held.erase(pointer)


func _request(screen_position: Vector2) -> void:
	Events.mine_requested.emit(get_viewport().get_canvas_transform().affine_inverse() * screen_position)
