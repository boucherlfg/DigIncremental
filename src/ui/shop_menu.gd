class_name ShopMenu
extends PanelContainer
## The seller's menu, at the top of the screen.

@export var config: ShopConfig

var sell_button := Button.new()
var close_button := Button.new()


func _ready() -> void:
	add_theme_stylebox_override("panel", _box(config.margin))
	var column := VBoxContainer.new()
	add_child(column)
	_add_button(column, sell_button, config.sell_all_text)
	_add_button(column, close_button, config.close_text)
	sell_button.pressed.connect(Events.sell_requested.emit)
	close_button.pressed.connect(hide)
	set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP, Control.PRESET_MODE_MINSIZE, int(config.margin))
	grow_horizontal = Control.GROW_DIRECTION_BOTH
	hide()
	Events.shop_open_requested.connect(show)
	Events.shop_close_requested.connect(hide)


func _add_button(parent: Node, button: Button, label: String) -> void:
	button.text = label
	# Without this, Space or Enter would press the button once it had been clicked.
	button.focus_mode = Control.FOCUS_NONE
	for state in ["normal", "hover", "pressed"]:
		button.add_theme_stylebox_override(state, _box(config.margin / 2))
	parent.add_child(button)


func _box(padding: float) -> StyleBoxTexture:
	var box := StyleBoxTexture.new()
	box.texture = config.panel
	box.set_texture_margin_all(2)
	box.set_content_margin_all(padding)
	return box
