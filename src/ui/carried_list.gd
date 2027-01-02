class_name CarriedList
extends VBoxContainer
## One line for each kind of block carried: its picture and how many. A picture
## fills up as one of those blocks is sold, and clicking it hurries the sale, which
## makes it shrink and spring back.

@export var config: CarriedConfig

## The kind on each line, from top to bottom.
var _kinds: Array[BlockType] = []
## How far along each kind's sale is.
var _sale_fractions: Dictionary[BlockType, float] = {}
## Seconds since each kind still springing back was clicked.
var _squashed: Dictionary[BlockType, float] = {}


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_theme_constant_override("separation", config.gap)
	Events.inventory_changed.connect(_on_inventory_changed)
	Events.sale_progressed.connect(_on_sale_progressed)
	Events.sale_boost_requested.connect(_on_boost_requested)


## Every frame, because sorting the lines puts their pictures back to full size.
func _process(delta: float) -> void:
	for block: BlockType in _squashed.keys():
		_squashed[block] += delta
	_show_squash()
	for block: BlockType in _squashed.keys():
		if _squashed[block] >= config.squash_seconds:
			_squashed.erase(block)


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
	_show_squash()


## The part of a line's picture that is filled, or an empty rectangle.
func sale_fill(line: int = 0) -> Rect2:
	if line >= get_child_count():
		return Rect2()
	var fill := get_child(line).get_child(0).get_child(0) as ColorRect
	return Rect2(fill.position, fill.size)


func _on_sale_progressed(block: BlockType, fraction: float) -> void:
	_sale_fractions[block] = fraction
	_show_sale()


## The size a line's picture is drawn at, as a part of its own.
func squash_of(line: int) -> float:
	return (get_child(line).get_child(0) as TextureRect).scale.x


func _on_boost_requested(block: BlockType) -> void:
	_squashed[block] = 0.0
	_show_squash()


## Lines are rebuilt as blocks come and go, so the squash is kept by kind.
func _show_squash() -> void:
	for i in mini(get_child_count(), _kinds.size()):
		var icon := get_child(i).get_child(0) as TextureRect
		var done := clampf(_squashed.get(_kinds[i], config.squash_seconds) / config.squash_seconds, 0.0, 1.0)
		icon.pivot_offset = icon.texture.get_size() / 2
		icon.scale = Vector2.ONE * lerpf(config.squash_scale, 1.0, done)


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
