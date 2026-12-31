class_name TouchJoystick
extends Node2D
## A floating joystick: appears under a thumb on the left half of the screen and
## turns its tilt into movement events.

@export var config: TouchConfig

var _finger: int = -1
var _direction: float = 0.0
var _knob := Sprite2D.new()


func _ready() -> void:
	var base := Sprite2D.new()
	base.texture = config.joystick_base
	add_child(base)
	_knob.texture = config.joystick_knob
	add_child(_knob)
	hide()


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed and _finger == -1 and event.position.x < get_viewport_rect().size.x / 2:
			_grab(event.index, event.position)
		elif not event.pressed and event.index == _finger:
			_release()
	elif event is InputEventScreenDrag and event.index == _finger:
		_tilt(event.position - position)


func _grab(finger: int, at: Vector2) -> void:
	_finger = finger
	position = at
	_knob.position = Vector2.ZERO
	show()


func _release() -> void:
	_finger = -1
	hide()
	_request(0.0)


func _tilt(offset: Vector2) -> void:
	_knob.position = offset.limit_length(config.joystick_radius)
	var dead := config.joystick_radius * config.joystick_dead_zone
	_request(signf(offset.x) if absf(offset.x) > dead else 0.0)


func _request(direction: float) -> void:
	if direction != _direction:
		_direction = direction
		Events.move_requested.emit(direction)
