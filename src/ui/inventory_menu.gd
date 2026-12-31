class_name InventoryMenu
extends PanelContainer
## Lists the carried blocks with their counts, and the money.

@export var config: InventoryUiConfig

var _capacity := Label.new()
var _rows := VBoxContainer.new()
var _money := Label.new()


func _ready() -> void:
	var style := StyleBoxTexture.new()
	style.texture = config.panel
	style.set_texture_margin_all(2)
	style.set_content_margin_all(config.margin)
	add_theme_stylebox_override("panel", style)
	position = Vector2(config.margin, config.margin * 2 + config.button.get_height())
	var column := VBoxContainer.new()
	add_child(column)
	column.add_child(_capacity)
	column.add_child(_rows)
	column.add_child(_money)
	hide()
	Events.inventory_toggle_requested.connect(_on_toggle_requested)
	Events.inventory_changed.connect(_on_inventory_changed)
	Events.money_changed.connect(_on_money_changed)


## The text of every line, from top to bottom.
func lines() -> PackedStringArray:
	var result := PackedStringArray([_capacity.text])
	for row in _rows.get_children():
		result.append((row.get_child(1) as Label).text)
	result.append(_money.text)
	return result


func _on_toggle_requested() -> void:
	visible = not visible


func _on_inventory_changed(counts: Dictionary, used: int, capacity: int) -> void:
	_capacity.text = config.capacity_format % [used, capacity]
	for row in _rows.get_children():
		row.free()
	for block: BlockType in counts:
		_rows.add_child(_make_row(block, counts[block]))
	reset_size()


func _on_money_changed(money: int) -> void:
	_money.text = config.money_format % money


func _make_row(block: BlockType, count: int) -> HBoxContainer:
	var row := HBoxContainer.new()
	var icon := TextureRect.new()
	icon.texture = block.icon
	icon.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	row.add_child(icon)
	var label := Label.new()
	label.text = config.block_format % [block.display_name, count]
	row.add_child(label)
	return row
