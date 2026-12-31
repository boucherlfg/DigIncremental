class_name FullscreenButton
extends TextureButton
## A button in the top right corner that asks to toggle full screen.

@export var config: ScreenConfig


func _ready() -> void:
	texture_normal = config.fullscreen_button
	# Without this, Space or Enter would press the button once it had been clicked.
	focus_mode = Control.FOCUS_NONE
	set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT, Control.PRESET_MODE_MINSIZE, int(config.fullscreen_margin))
	pressed.connect(Events.fullscreen_requested.emit)
