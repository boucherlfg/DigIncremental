class_name ShopMenu
extends PanelContainer
## The seller's menu: the skill tree, the money and the sell button.

@export var config: ShopConfig

var sell_button := Button.new()
var close_button := Button.new()
var tree := SkillTreeView.new()
var _money := Label.new()


func _ready() -> void:
	add_theme_stylebox_override("panel", _box(config.margin))
	var column := VBoxContainer.new()
	add_child(column)
	tree.config = config
	column.add_child(tree)
	var row := HBoxContainer.new()
	column.add_child(row)
	_add_button(row, sell_button, config.sell_all_text)
	row.add_child(_money)
	_add_button(row, close_button, config.close_text)
	Events.money_changed.connect(_on_money_changed)
	sell_button.pressed.connect(Events.sell_requested.emit)
	close_button.pressed.connect(hide)
	set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	grow_horizontal = Control.GROW_DIRECTION_BOTH
	grow_vertical = Control.GROW_DIRECTION_BOTH
	hide()
	Events.shop_open_requested.connect(show)
	Events.shop_close_requested.connect(hide)


func _on_money_changed(money: int) -> void:
	_money.text = config.money_format % money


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
