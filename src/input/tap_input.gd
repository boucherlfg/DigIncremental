class_name TapInput
extends Node2D
## Turns taps and clicks into mine requests at the matching world position.

@export var config: MiningConfig

## Where each finger that may still be tapping first landed, by finger index.
var _taps: Dictionary[int, Vector2] = {}


func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		# Touches also arrive as emulated clicks; they are handled as touches.
		if event.pressed and event.button_index == MOUSE_BUTTON_LEFT and event.device != InputEvent.DEVICE_ID_EMULATION:
			_request(event.position)
	elif event is InputEventScreenTouch:
		if event.pressed:
			_taps[event.index] = event.position
		elif _taps.erase(event.index) and not event.canceled:
			_request(event.position)
	elif event is InputEventScreenDrag and _taps.has(event.index):
		if _taps[event.index].distance_to(event.position) > config.tap_slop:
			_taps.erase(event.index)


func _request(screen_position: Vector2) -> void:
	Events.mine_requested.emit(get_viewport().get_canvas_transform().affine_inverse() * screen_position)
