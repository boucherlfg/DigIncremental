class_name JumpPips
extends HBoxContainer
## One pip for each jump the character has, lit while it is still unused.
## Sits under the full screen button, in the top right corner.

@export var config: JumpPipsConfig


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_theme_constant_override("separation", config.gap)
	set_anchors_preset(Control.PRESET_TOP_RIGHT)
	grow_horizontal = Control.GROW_DIRECTION_BEGIN
	offset_left = -config.margin.x
	offset_right = -config.margin.x
	offset_top = config.margin.y
	offset_bottom = config.margin.y
	Events.jumps_changed.connect(_on_jumps_changed)


func _on_jumps_changed(left: int, total: int) -> void:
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
