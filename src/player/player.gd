class_name Player
extends CharacterBody2D
## Moves the player body in response to movement events.

@export var config: PlayerConfig

var _direction: float = 0.0
var _jump_queued: bool = false
var _bonus := SkillBonus.new()
var _air_jumps: int = 0
var _air_jumps_left: int = 0
## The last jumps reported, as (left, total).
var _reported_jumps := Vector2i(-1, -1)


func _ready() -> void:
	# Off the ground's layer, so that nothing else comes to rest on the character.
	collision_layer = 2
	position = config.spawn_position
	_add_collision()
	Events.move_requested.connect(_on_move_requested)
	Events.jump_requested.connect(_on_jump_requested)
	Events.skill_changed.connect(_on_skill_changed)


func _physics_process(delta: float) -> void:
	if is_on_floor():
		_air_jumps_left = _air_jumps
	_steer(delta)
	_jump_queued = false
	_step_up(delta)
	move_and_slide()
	Events.player_moved.emit(position, is_on_floor())
	_report_jumps()


## Walking, falling and jumping.
func _steer(delta: float) -> void:
	velocity.x = _direction * config.speed
	velocity.y += config.gravity * delta
	if _jump_queued:
		if is_on_floor():
			velocity.y = -_jump_velocity()
		elif _air_jumps_left > 0:
			_air_jumps_left -= 1
			velocity.y = -_jump_velocity()
			Events.air_jumped.emit(global_position + Vector2(0, config.size.y / 2))


## Walking into a ledge no taller than a step carries the character onto it.
func _step_up(delta: float) -> void:
	if not is_on_floor() or velocity.x == 0.0 or velocity.y < 0.0:
		return
	var ahead := Vector2(velocity.x * delta, 0.0)
	var up := Vector2(0.0, -config.step_height)
	# Blocked ahead, but free once raised: there is room above and the ledge is low.
	if not test_move(global_transform, ahead) or test_move(global_transform, up) \
			or test_move(global_transform.translated(up), ahead):
		return
	global_position += up + ahead
	move_and_collide(-up)
	velocity.x = 0.0


func _report_jumps() -> void:
	# The jump from the ground is gone once in the air, however the character left it.
	var left := 1 + _air_jumps if is_on_floor() else mini(_air_jumps_left, _air_jumps)
	var jumps := Vector2i(left, 1 + _air_jumps)
	if jumps != _reported_jumps:
		_reported_jumps = jumps
		Events.jumps_changed.emit(jumps.x, jumps.y)


func _on_move_requested(direction: float) -> void:
	_direction = direction


func _on_jump_requested() -> void:
	_jump_queued = true


## The take-off speed that climbs the extra height on top of the normal jump.
func _jump_velocity() -> float:
	return sqrt(config.jump_velocity * config.jump_velocity + 2.0 * config.gravity * _bonus.of(&"jump"))


func _on_skill_changed(skill: SkillData, owned: bool) -> void:
	_bonus.take(skill, owned)
	_air_jumps = roundi(_bonus.of(&"air_jump"))


func _add_collision() -> void:
	var shape := RectangleShape2D.new()
	shape.size = config.size
	var collision := CollisionShape2D.new()
	collision.shape = shape
	add_child(collision)
