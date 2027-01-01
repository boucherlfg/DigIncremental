class_name Afterimages
extends Node2D
## Leaves fading copies of the character along the path of a dash.

@export var config: AfterimageConfig

var _player_position := Vector2.INF
var _dashing_left: float = 0.0
var _since_copy: float = 0.0
var _ages: Dictionary[Sprite2D, float] = {}


func _ready() -> void:
	Events.player_moved.connect(_on_player_moved)
	Events.dash_started.connect(_on_dash_started)


func _physics_process(delta: float) -> void:
	for copy: Sprite2D in _ages.keys():
		_ages[copy] += delta
		if _ages[copy] >= config.fade_seconds:
			_ages.erase(copy)
			copy.free()
			continue
		copy.modulate.a = config.tint.a * (1.0 - _ages[copy] / config.fade_seconds)
	if _dashing_left <= 0.0:
		return
	_dashing_left -= delta
	_since_copy += delta
	if _since_copy >= config.interval:
		_leave_copy()


func _on_player_moved(at: Vector2, _on_floor: bool) -> void:
	_player_position = at


## The first copy marks where the dash set off from.
func _on_dash_started(_velocity: Vector2, seconds: float) -> void:
	_dashing_left = seconds
	_leave_copy()


func _leave_copy() -> void:
	_since_copy = 0.0
	if not _player_position.is_finite():
		return
	var copy := Sprite2D.new()
	copy.texture = config.sprite
	copy.position = to_local(_player_position)
	copy.modulate = config.tint
	add_child(copy)
	_ages[copy] = 0.0
