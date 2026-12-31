class_name FullscreenToggle
extends Node
## Switches the window in and out of full screen.


func _ready() -> void:
	Events.fullscreen_requested.connect(_on_fullscreen_requested)


static func next_mode(current: DisplayServer.WindowMode) -> DisplayServer.WindowMode:
	if current == DisplayServer.WINDOW_MODE_FULLSCREEN:
		return DisplayServer.WINDOW_MODE_WINDOWED
	return DisplayServer.WINDOW_MODE_FULLSCREEN


## Browsers only allow this while an input event is being handled, so it is not deferred.
func _on_fullscreen_requested() -> void:
	DisplayServer.window_set_mode(next_mode(DisplayServer.window_get_mode()))
