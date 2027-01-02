class_name BombCounter
extends HBoxContainer
## How many bombs are ready, out of how many, in the top right corner.

@export var config: BombConfig

var _count := Label.new()


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var icon := TextureRect.new()
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icon.texture = config.icon
	icon.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	add_child(icon)
	add_child(_count)
	set_anchors_preset(Control.PRESET_TOP_RIGHT)
	grow_horizontal = Control.GROW_DIRECTION_BEGIN
	offset_left = -config.count_margin.x
	offset_right = -config.count_margin.x
	offset_top = config.count_margin.y
	offset_bottom = config.count_margin.y
	hide()
	Events.bombs_changed.connect(_on_bombs_changed)


func _on_bombs_changed(ready_bombs: int, total: int) -> void:
	visible = total > 0
	_count.text = config.count_format % [ready_bombs, total]
