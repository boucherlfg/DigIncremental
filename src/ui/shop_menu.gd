class_name ShopMenu
extends PanelContainer
## The seller's full screen menu: lays out the skill tree, the money and the close button.

@export var config: ShopConfig

var close_button := Button.new()
var tree := SkillTreeView.new()
var view := PanZoom.new()
var money := TappableMoney.new()


func _ready() -> void:
	add_theme_stylebox_override("panel", _box(config.background, config.margin))
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var body := Control.new()
	add_child(body)

	tree.config = config
	view.config = config
	view.content = tree
	view.add_child(tree)
	body.add_child(view)
	view.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	money.config = config
	body.add_child(money)
	money.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT, Control.PRESET_MODE_MINSIZE)
	money.grow_vertical = Control.GROW_DIRECTION_BEGIN

	_add_button(body, close_button, config.close_text)
	close_button.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT, Control.PRESET_MODE_MINSIZE)
	close_button.grow_horizontal = Control.GROW_DIRECTION_BEGIN

	close_button.pressed.connect(hide)
	hide()
	visibility_changed.connect(func() -> void: Events.shop_visibility_changed.emit(visible))
	Events.shop_open_requested.connect(show)
	Events.shop_close_requested.connect(hide)


## Escape, the built-in cancel action, closes it like the X.
func _unhandled_key_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("ui_cancel"):
		hide()
		get_viewport().set_input_as_handled()


func _add_button(parent: Node, button: Button, label: String) -> void:
	button.text = label
	# Without this, Space or Enter would press the button once it had been clicked.
	button.focus_mode = Control.FOCUS_NONE
	button.custom_minimum_size = config.button_size
	for state in ["normal", "hover", "pressed", "disabled"]:
		button.add_theme_stylebox_override(state, _box(config.node, config.margin / 2))
	button.add_theme_color_override("font_disabled_color", Color.WHITE)
	parent.add_child(button)


func _box(texture: Texture2D, padding: float) -> StyleBoxTexture:
	var box := StyleBoxTexture.new()
	box.texture = texture
	box.set_texture_margin_all(2)
	box.set_content_margin_all(padding)
	return box
