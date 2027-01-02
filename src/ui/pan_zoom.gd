class_name PanZoom
extends Control
## Lets the player drag its content around and zoom it, by mouse or by touch.

@export var config: ShopConfig

## Set by the parent: the child that is moved and scaled.
var content: Control

var zoom: float = 1.0
## How far the content has been dragged from the middle.
var pan := Vector2.ZERO

## Where each pointer that is down is, by finger index, -1 for the mouse.
var _pointers: Dictionary[int, Vector2] = {}
var _travelled: float = 0.0


func _ready() -> void:
	clip_contents = true
	resized.connect(_apply)
	visibility_changed.connect(func() -> void: _pointers.clear())
	# The content may grow as it is filled.
	content.minimum_size_changed.connect(_apply)
	_apply()


## Events are only watched, never consumed, so that the buttons still work.
func _input(event: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	var emulated := event is InputEventMouse and event.device == InputEvent.DEVICE_ID_EMULATION
	if emulated:
		return
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			_set_pointer(-1, event.position, event.pressed)
		elif event.pressed and event.button_index == MOUSE_BUTTON_WHEEL_UP:
			zoom_at(event.position, config.zoom_step)
		elif event.pressed and event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			zoom_at(event.position, 1.0 / config.zoom_step)
	elif event is InputEventMouseMotion:
		_move_pointer(-1, event.position)
	elif event is InputEventScreenTouch:
		_set_pointer(event.index, event.position, event.pressed)
	elif event is InputEventScreenDrag:
		_move_pointer(event.index, event.position)
	elif event is InputEventMagnifyGesture:
		zoom_at(event.position, event.factor)


## Zooms so that whatever is under this screen point stays under it.
func zoom_at(screen_point: Vector2, factor: float) -> void:
	var local := get_global_transform().affine_inverse() * screen_point
	var new_zoom := clampf(zoom * factor, config.min_zoom, config.max_zoom)
	var from_middle := local - size / 2 - pan
	pan += from_middle * (1.0 - new_zoom / zoom)
	zoom = new_zoom
	_apply()


func _set_pointer(pointer: int, at: Vector2, down: bool) -> void:
	if not down:
		_pointers.erase(pointer)
		return
	if _pointers.is_empty():
		_travelled = 0.0
		Events.tree_pressed.emit()
	_pointers[pointer] = at


## One pointer drags; two also pinch.
func _move_pointer(pointer: int, at: Vector2) -> void:
	if not _pointers.has(pointer):
		return
	var old_middle := _middle()
	var old_spread := _spread()
	_travelled += _pointers[pointer].distance_to(at)
	_pointers[pointer] = at
	if _pointers.size() > 1 or _travelled > config.drag_threshold:
		Events.tree_dragged.emit()
		pan += _middle() - old_middle
		if old_spread > 0.0:
			zoom_at(_middle(), _spread() / old_spread)
		_apply()


func _middle() -> Vector2:
	var total := Vector2.ZERO
	for at: Vector2 in _pointers.values():
		total += at
	return total / _pointers.size()


func _spread() -> float:
	if _pointers.size() < 2:
		return 0.0
	var points := _pointers.values()
	return (points[0] as Vector2).distance_to(points[1])


func _apply() -> void:
	if content == null:
		return
	content.scale = Vector2.ONE * zoom
	content.size = content.get_combined_minimum_size()
	content.position = size / 2 + pan - content.size * zoom / 2
