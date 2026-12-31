class_name ShopMenu
extends PanelContainer
## The seller's full screen menu: lays out the skill tree, the money and the buttons.

@export var config: ShopConfig

var sell_button := Button.new()
var close_button := Button.new()
var tree := SkillTreeView.new()
var view := PanZoom.new()
var money := MoneyCounter.new()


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

	var row := HBoxContainer.new()
	body.add_child(row)
	_add_button(row, sell_button, config.sell_all_text)
	money.config = config
	row.add_child(money)
	row.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	row.grow_vertical = Control.GROW_DIRECTION_BEGIN

	_add_button(body, close_button, config.close_text)
	close_button.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT, Control.PRESET_MODE_MINSIZE)
	close_button.grow_horizontal = Control.GROW_DIRECTION_BEGIN

	sell_button.pressed.connect(Events.sell_requested.emit)
	close_button.pressed.connect(hide)
	hide()
	visibility_changed.connect(func() -> void: Events.shop_visibility_changed.emit(visible))
	Events.shop_open_requested.connect(show)
	Events.shop_close_requested.connect(hide)
	Events.inventory_changed.connect(_on_inventory_changed)


## Nothing to sell grays the button out.
func _on_inventory_changed(_counts: Dictionary, used: int, _capacity: int) -> void:
	sell_button.disabled = used == 0
	sell_button.modulate = config.locked_tint if used == 0 else Color.WHITE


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
