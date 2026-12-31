class_name JumpButton
extends TouchScreenButton
## Requests a jump when touched.

@export var config: TouchConfig


func _ready() -> void:
	texture_normal = config.jump_button
	get_viewport().size_changed.connect(_place)
	_place()
	pressed.connect(Events.jump_requested.emit)


func _place() -> void:
	var center := get_viewport_rect().size - config.jump_button_offset
	position = center - config.jump_button.get_size() / 2
