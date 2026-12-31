class_name JumpTumble
extends Sprite2D
## The character's picture during a jump: the head swings toward where it is flying,
## then turns upright as it bounces on landing. The collision body never turns.

@export var player_config: PlayerConfig
@export var config: AnimationConfig

var _last_position := Vector2.INF
var _was_on_floor: bool = true
var _tumbling: bool = false
var _heading: float = 0.0
var _bounce_left: float = 0.0
var _landing_rotation: float = 0.0


func _ready() -> void:
	texture = player_config.sprite
	Events.player_moved.connect(_on_player_moved)


func _physics_process(delta: float) -> void:
	if _tumbling:
		# Eases toward the heading, taking the short way round.
		var eased := lerp_angle(rotation, _heading, 1.0 - exp(-config.follow_speed * delta))
		rotation = wrapf(eased, -PI, PI)
	elif _bounce_left > 0.0:
		_bounce_left = maxf(_bounce_left - delta, 0.0)
		var progress := 1.0 - _bounce_left / config.bounce_seconds
		position = Vector2.UP * sin(progress * PI) * config.bounce_height
		# Arrives upright exactly as the bounce ends.
		rotation = lerp_angle(_landing_rotation, 0.0, progress) if _bounce_left > 0.0 else 0.0


func _on_player_moved(at: Vector2, on_floor: bool) -> void:
	var step := at - _last_position if _last_position.is_finite() else Vector2.ZERO
	# Only a jump starts a tumble: stepping or falling into a hole does not.
	if _was_on_floor and not on_floor and step.y < 0.0:
		_tumbling = true
		_bounce_left = 0.0
		position = Vector2.ZERO
	if _tumbling:
		if on_floor:
			_tumbling = false
			_bounce_left = config.bounce_seconds
			_landing_rotation = rotation
		elif not step.is_zero_approx():
			# The picture's head is up, a quarter turn before an angle of zero.
			_heading = step.angle() + PI / 2
	_last_position = at
	_was_on_floor = on_floor
