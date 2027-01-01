class_name TappableMoney
extends MoneyCounter
## The money as something that can be clicked or tapped.


func _ready() -> void:
	super()
	# Labels ignore the pointer unless told otherwise. A touch arrives as a click too.
	mouse_filter = Control.MOUSE_FILTER_STOP
	vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	custom_minimum_size = config.button_size


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		Events.money_tapped.emit()
