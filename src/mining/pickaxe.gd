class_name Pickaxe
extends Node
## Decides what the pickaxe can reach, and when a mine request becomes a swing.

@export var config: MiningConfig

var _player_position := Vector2.INF
var _cooldown_left: float = 0.0
var _inventory_full: bool = false
## What the skill tree adds, by skill id.
var _bonus: Dictionary[StringName, float] = {}


func _ready() -> void:
	Events.player_moved.connect(_on_player_moved)
	Events.mine_requested.connect(_on_mine_requested)
	Events.aim_changed.connect(_on_aim_changed)
	Events.inventory_changed.connect(_on_inventory_changed)
	Events.skill_changed.connect(_on_skill_changed)
	Events.hit_landed.connect(_on_hit_landed)


func _physics_process(delta: float) -> void:
	if _cooldown_left > 0.0:
		_cooldown_left = maxf(_cooldown_left - delta, 0.0)
		_publish_charge()


func reach() -> float:
	return config.reach + _bonus.get(&"reach", 0.0)


func damage() -> float:
	return 1.0 + _bonus.get(&"damage", 0.0)


func radius() -> float:
	return _bonus.get(&"radius", 0.0)


func cooldown() -> float:
	return maxf(config.hit_cooldown - _bonus.get(&"speed", 0.0), 0.05)


func _on_skill_changed(skill: SkillData, level: int) -> void:
	_bonus[skill.id] = skill.per_level * level


func _on_player_moved(position: Vector2, _on_floor: bool) -> void:
	_player_position = position


## Whatever claims the ray reacts to the click; otherwise it is a swing at the tiles.
func _on_mine_requested(at: Vector2) -> void:
	if not _player_position.is_finite():
		return
	var ray := _cast(at)
	if ray.action.is_valid():
		ray.action.call()
	elif _inventory_full and _in_reach(at):
		Events.mine_refused.emit(at, radius())
	elif _cooldown_left == 0.0 and _in_reach(at):
		Events.hit_requested.emit(at, damage(), radius())


func _on_aim_changed(at: Vector2) -> void:
	var can_mine := at.is_finite() and _player_position.is_finite() and not _inventory_full
	if can_mine and _in_reach(at) and not _cast(at).action.is_valid():
		Events.target_requested.emit(at, radius())
	else:
		Events.target_requested.emit(Vector2.INF, 0.0)


func _in_reach(at: Vector2) -> bool:
	return _player_position.distance_to(at) <= reach()


func _on_inventory_changed(_counts: Dictionary, used: int, capacity: int) -> void:
	_inventory_full = used >= capacity


func _cast(toward: Vector2) -> AimRay:
	var ray := AimRay.new(_player_position, toward, reach())
	Events.ray_obstructed.emit(ray)
	Events.ray_probed.emit(ray)
	return ray


## Only a hit that lands starts the cooldown, so tapping empty air costs nothing.
func _on_hit_landed(_at: Vector2) -> void:
	_cooldown_left = cooldown()
	_publish_charge()


func _publish_charge() -> void:
	Events.cooldown_changed.emit(clampf(1.0 - _cooldown_left / cooldown(), 0.0, 1.0))
