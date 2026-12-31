class_name DigButton
extends Button
## Requests a dig when pressed.

@export var ui_text: UiText


func _ready() -> void:
	text = ui_text.dig_button
	pressed.connect(Events.dig_requested.emit)
