class_name TouchControls
extends CanvasLayer
## Shows its children only on devices with a touchscreen.


func _ready() -> void:
	visible = DisplayServer.is_touchscreen_available()
