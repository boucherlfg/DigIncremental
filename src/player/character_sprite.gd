class_name CharacterSprite
extends Sprite2D
## Animates the character's picture: bobs while walking on the ground and darts toward each hit.
## Only the picture moves; the body that collides stays put.

@export var player_config: PlayerConfig
@export var config: AnimationConfig

var _player_position := Vector2.INF
var _walking: bool = false
var _walk_time: float = 0.0
var _lunge_direction := Vector2.ZERO
var _lunge_left: float = 0.0


func _ready() -> void:
	texture = player_config.sprite
	Events.player_moved.connect(_on_player_moved)
	Events.hit_landed.connect(_on_hit_landed)


func _physics_process(delta: float) -> void:
	_walk_time = _walk_time + delta if _walking else 0.0
	_lunge_left = maxf(_lunge_left - delta, 0.0)
	position = _bob() + _lunge()


func _bob() -> Vector2:
	return Vector2.UP * absf(sin(_walk_time * PI * config.bobs_per_second)) * config.bob_height


func _lunge() -> Vector2:
	var progress := 1.0 - _lunge_left / config.lunge_seconds
	return _lunge_direction * sin(progress * PI) * config.lunge_distance


func _on_player_moved(at: Vector2, on_floor: bool) -> void:
	_walking = on_floor and _player_position.is_finite() and not is_equal_approx(at.x, _player_position.x)
	_player_position = at


func _on_hit_landed(at: Vector2) -> void:
	_lunge_direction = _player_position.direction_to(at)
	_lunge_left = config.lunge_seconds
