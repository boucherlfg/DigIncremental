class_name MouseCursor
extends TextureProgressBar
## A circle that stands in for the mouse arrow, fills as the pickaxe recharges and
## turns red when a swing is refused.

@export var config: MiningConfig

var _red_left: float = 0.0
## How big the circle is over the level; over the menu it is always the smallest.
var _level_diameter: float = 0.0
var _menu_open: bool = false


func _ready() -> void:
	texture_under = config.cursor_ring
	texture_progress = config.cursor_fill
	fill_mode = FILL_BOTTOM_TO_TOP
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	# Smooth, unlike the pixel art: the circle is shown far smaller than its picture.
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	max_value = 1.0
	step = 0.0
	value = 1.0
	size = texture_under.get_size()
	_level_diameter = config.hit_diameter
	_set_diameter(_level_diameter)
	hide()
	Events.pointer_moved.connect(_on_pointer_moved)
	Events.cooldown_changed.connect(_on_cooldown_changed)
	Events.cells_refused.connect(_on_cells_refused)
	Events.skill_changed.connect(_on_skill_changed)
	Events.shop_visibility_changed.connect(_on_shop_visibility_changed)


func _process(delta: float) -> void:
	if _red_left <= 0.0:
		return
	_red_left -= delta
	if _red_left <= 0.0:
		modulate = Color.WHITE


func _on_cells_refused(_cells: Array[Vector2i]) -> void:
	modulate = config.refused_tint
	_red_left = config.refused_seconds


func _exit_tree() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


## The arrow is only hidden while the circle is there to replace it.
func _on_pointer_moved(screen_position: Vector2) -> void:
	visible = screen_position.is_finite()
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN if visible else Input.MOUSE_MODE_VISIBLE
	if visible:
		position = screen_position - size * scale / 2


## Keeps the circle centred where it was while it changes size.
func _set_diameter(diameter: float) -> void:
	var center := position + size * scale / 2
	scale = Vector2.ONE * diameter / size.x
	position = center - size * scale / 2


func _on_skill_changed(skill: SkillData, level: int) -> void:
	if skill.id == &"radius":
		_level_diameter = maxf(config.hit_diameter, 2.0 * skill.per_level * level)
		if not _menu_open:
			_set_diameter(_level_diameter)


func _on_shop_visibility_changed(open: bool) -> void:
	_menu_open = open
	_set_diameter(config.hit_diameter if open else _level_diameter)


func _on_cooldown_changed(charge: float) -> void:
	value = charge
