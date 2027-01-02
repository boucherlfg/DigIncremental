class_name CarriedList
extends VBoxContainer
## One line for each kind of block carried: its picture and how many. A picture
## fills up as one of those blocks is sold, and clicking it hurries the sale.

@export var config: CarriedConfig

## The kind on each line, from top to bottom.
var _kinds: Array[BlockType] = []
## How far along each kind's sale is.
var _sale_fractions: Dictionary[BlockType, float] = {}


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_theme_constant_override("separation", config.gap)
	Events.inventory_changed.connect(_on_inventory_changed)
	Events.sale_progressed.connect(_on_sale_progressed)


## The count on every line, from top to bottom.
func counts() -> PackedStringArray:
	var result := PackedStringArray()
	for row in get_children():
		result.append((row.get_child(1) as Label).text)
	return result


func _on_inventory_changed(carried: Dictionary, _used: int, _capacity: int) -> void:
	for row in get_children():
		# Not freed on the spot: a click on one of these rows can be what got us here.
		remove_child(row)
		row.queue_free()
	_kinds.assign(carried.keys())
	for block: BlockType in _sale_fractions.keys():
		if not carried.has(block):
			_sale_fractions.erase(block)
	for block: BlockType in carried:
		add_child(_make_row(block, carried[block]))
	_show_sale()


## The part of a line's picture that is filled, or an empty rectangle.
func sale_fill(line: int = 0) -> Rect2:
	if line >= get_child_count():
		return Rect2()
	var fill := get_child(line).get_child(0).get_child(0) as ColorRect
	return Rect2(fill.position, fill.size)


func _on_sale_progressed(block: BlockType, fraction: float) -> void:
	_sale_fractions[block] = fraction
	_show_sale()


## Each picture fills from the bottom.
func _show_sale() -> void:
	for i in get_child_count():
		var icon := get_child(i).get_child(0) as TextureRect
		var full := icon.texture.get_size()
		var fill := icon.get_child(0) as ColorRect
		# Whole pixels: Godot snaps the position but not the size to them, so a
		# fraction would make the bottom edge hop as the fill rises.
		var height := roundf(full.y * _sale_fractions.get(_kinds[i], 0.0))
		fill.position = Vector2(0, full.y - height)
		fill.size = Vector2(full.x, height)


## A finger counts for itself, so that it works while another is on the joystick;
## the click that the first finger also sends is not counted twice.
func _on_icon_input(event: InputEvent, block: BlockType) -> void:
	var tapped: bool = event is InputEventScreenTouch and event.pressed
	var clicked: bool = event is InputEventMouseButton and event.pressed \
		and event.button_index == MOUSE_BUTTON_LEFT and event.device != InputEvent.DEVICE_ID_EMULATION
	if tapped or clicked:
		Events.sale_boost_requested.emit(block)


func _make_row(block: BlockType, count: int) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var icon := TextureRect.new()
	icon.gui_input.connect(_on_icon_input.bind(block))
	# Takes the click from the ground behind it; elsewhere clicks mine as usual.
	icon.mouse_filter = Control.MOUSE_FILTER_STOP
	icon.texture = block.icon
	icon.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	# Keeps it exactly the size of its picture, so that the fill lines up.
	icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var fill := ColorRect.new()
	fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fill.color = config.sale_fill
	icon.add_child(fill)
	row.add_child(icon)
	var label := Label.new()
	label.text = config.count_format % count
	row.add_child(label)
	return row
