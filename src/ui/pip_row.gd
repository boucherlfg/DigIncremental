class_name PipRow
extends HBoxContainer
## A row of pips in the top right corner, one for each charge of something, lit while
## it is still unused.

@export var config: PipsConfig


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_theme_constant_override("separation", config.gap)
	set_anchors_preset(Control.PRESET_TOP_RIGHT)
	grow_horizontal = Control.GROW_DIRECTION_BEGIN
	offset_left = -config.margin.x
	offset_right = -config.margin.x
	offset_top = config.margin.y
	offset_bottom = config.margin.y


func show_charges(left: int, total: int) -> void:
	while get_child_count() < total:
		add_child(_make_pip())
	for i in get_child_count():
		(get_child(i) as TextureRect).texture = config.full if i < left else config.empty
		(get_child(i) as TextureRect).visible = i < total


func _make_pip() -> TextureRect:
	var pip := TextureRect.new()
	pip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pip.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pip.custom_minimum_size = config.pip_size
	return pip
