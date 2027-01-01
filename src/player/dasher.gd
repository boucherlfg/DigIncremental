class_name Dasher
extends Node
## Counts the dashes the character has, and starts one toward the mouse when asked.

@export var config: DashConfig

var _player_position := Vector2.INF
var _aim := Vector2.INF
## Dashes bought; none until the skill is.
var _charges: int = 0
## Time until each used dash comes back.
var _recharging: Array[float] = []
var _dashing_left: float = 0.0
## The last dashes reported, as (ready, total).
var _reported := Vector2i.ZERO
## What the skill tree adds, by skill id.
var _bonus: Dictionary[StringName, float] = {}


func _ready() -> void:
	Events.player_moved.connect(_on_player_moved)
	Events.aim_changed.connect(_on_aim_changed)
	Events.dash_requested.connect(_on_dash_requested)
	Events.skill_changed.connect(_on_skill_changed)


func _physics_process(delta: float) -> void:
	_dashing_left = maxf(_dashing_left - delta, 0.0)
	for i in range(_recharging.size() - 1, -1, -1):
		_recharging[i] -= delta
		if _recharging[i] <= 0.0:
			_recharging.remove_at(i)
	_report()


func ready_dashes() -> int:
	return maxi(_charges - _recharging.size(), 0)


func distance() -> float:
	return config.distance + _bonus.get(&"dash_distance", 0.0)


func cooldown() -> float:
	return maxf(config.cooldown - _bonus.get(&"dash_cooldown", 0.0), 0.05)


func _on_player_moved(at: Vector2, _on_floor: bool) -> void:
	_player_position = at


func _on_aim_changed(at: Vector2) -> void:
	_aim = at


## A dash under way is finished before the next, so that none is wasted.
func _on_dash_requested() -> void:
	if ready_dashes() == 0 or _dashing_left > 0.0:
		return
	if not _aim.is_finite() or not _player_position.is_finite() or _aim.is_equal_approx(_player_position):
		return
	_recharging.append(cooldown())
	_dashing_left = config.seconds
	var velocity := _player_position.direction_to(_aim) * distance() / config.seconds
	Events.dash_started.emit(velocity, config.seconds)
	_report()


func _on_skill_changed(skill: SkillData, level: int) -> void:
	_bonus[skill.id] = skill.per_level * level
	if skill.id == &"dash":
		_charges = roundi(skill.per_level * level)
		_report()


func _report() -> void:
	var dashes := Vector2i(ready_dashes(), _charges)
	if dashes != _reported:
		_reported = dashes
		Events.dashes_changed.emit(dashes.x, dashes.y)
