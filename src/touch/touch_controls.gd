class_name TouchControls
extends CanvasLayer
## Shows its children only on touchscreens, and not while the menu is open.


func _ready() -> void:
	visible = DisplayServer.is_touchscreen_available()
	Events.shop_visibility_changed.connect(_on_shop_visibility_changed)


func _on_shop_visibility_changed(open: bool) -> void:
	visible = not open and DisplayServer.is_touchscreen_available()
	process_mode = Node.PROCESS_MODE_DISABLED if open else Node.PROCESS_MODE_INHERIT
