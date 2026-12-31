class_name LandingBounce
extends Sprite2D
## The character's picture, which hops a little on landing from a jump.
## The collision body does not move.

@export var player_config: PlayerConfig
@export var config: AnimationConfig

var _last_position := Vector2.INF
var _was_on_floor: bool = true
var _jumping: bool = false
var _bounce_left: float = 0.0


func _ready() -> void:
	texture = player_config.sprite
	Events.player_moved.connect(_on_player_moved)


func _physics_process(delta: float) -> void:
	if _bounce_left <= 0.0:
		return
	_bounce_left = maxf(_bounce_left - delta, 0.0)
	var progress := 1.0 - _bounce_left / config.bounce_seconds
	position = Vector2.UP * sin(progress * PI) * config.bounce_height


func _on_player_moved(at: Vector2, on_floor: bool) -> void:
	var rising := _last_position.is_finite() and at.y < _last_position.y
	# Only a jump ends in a bounce: stepping or falling into a hole does not.
	if _was_on_floor and not on_floor and rising:
		_jumping = true
		_bounce_left = 0.0
		position = Vector2.ZERO
	elif _jumping and on_floor:
		_jumping = false
		_bounce_left = config.bounce_seconds
	_last_position = at
	_was_on_floor = on_floor
