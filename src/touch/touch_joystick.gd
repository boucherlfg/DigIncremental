class_name TouchJoystick
extends Node2D
## A fixed joystick: turns the tilt of a thumb that landed on it into movement events.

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
	get_viewport().size_changed.connect(_place)
	Events.shop_visibility_changed.connect(_on_shop_visibility_changed)
	_place()


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed and _finger == -1 and position.distance_to(event.position) <= config.joystick_radius:
			_grab(event.index, event.position - position)
			get_viewport().set_input_as_handled()
		elif not event.pressed and event.index == _finger:
			_release()
	elif event is InputEventScreenDrag and event.index == _finger:
		_tilt(event.position - position)


## A thumb that is down when the menu opens must not keep the character walking.
func _on_shop_visibility_changed(open: bool) -> void:
	if open:
		_release()


func _place() -> void:
	var height := get_viewport_rect().size.y
	position = Vector2(config.joystick_offset.x, height - config.joystick_offset.y)


func _grab(finger: int, offset: Vector2) -> void:
	_finger = finger
	_tilt(offset)


func _release() -> void:
	_finger = -1
	_knob.position = Vector2.ZERO
	_request(0.0)


func _tilt(offset: Vector2) -> void:
	_knob.position = offset.limit_length(config.joystick_radius)
	var dead := config.joystick_radius * config.joystick_dead_zone
	_request(signf(offset.x) if absf(offset.x) > dead else 0.0)


func _request(direction: float) -> void:
	if direction != _direction:
		_direction = direction
		Events.move_requested.emit(direction)
