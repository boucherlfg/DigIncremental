class_name JumpButton
extends TouchScreenButton
## Requests a jump when touched.

@export var config: TouchConfig


func _ready() -> void:
	texture_normal = config.jump_button
	position = config.jump_button_center - config.jump_button.get_size() / 2
	pressed.connect(Events.jump_requested.emit)
