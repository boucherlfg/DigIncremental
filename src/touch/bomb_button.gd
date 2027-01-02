class_name BombButton
extends TouchScreenButton
## Requests a bomb throw when touched. Shown once there are bombs.

@export var config: BombConfig


func _ready() -> void:
	texture_normal = config.button
	hide()
	get_viewport().size_changed.connect(_place)
	_place()
	pressed.connect(Events.bomb_throw_requested.emit.bind(Vector2.INF))
	Events.bombs_changed.connect(func(_ready_bombs: int, total: int) -> void: visible = total > 0)


func _place() -> void:
	var center := get_viewport_rect().size - config.button_offset
	position = center - config.button.get_size() / 2
