class_name InventoryButton
extends TextureButton
## A button in the top left corner that opens and closes the inventory.

@export var config: InventoryUiConfig


func _ready() -> void:
	texture_normal = config.button
	# Without this, Space or Enter would press the button once it had been clicked.
	focus_mode = Control.FOCUS_NONE
	position = Vector2.ONE * config.margin
	pressed.connect(Events.inventory_toggle_requested.emit)
