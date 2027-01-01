class_name CornerColumn
extends VBoxContainer
## Stacks its children in the top left corner of the screen.

@export var config: CarriedConfig


func _ready() -> void:
	# Nothing here is clickable, so a click on it mines as anywhere else.
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_theme_constant_override("separation", config.gap)
	position = Vector2.ONE * config.margin
	(get_child(0) as Control).custom_minimum_size.y = config.money_height
