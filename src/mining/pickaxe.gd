class_name Pickaxe
extends Node
## Decides what the pickaxe can reach, and when a mine request becomes a swing.

@export var config: MiningConfig

## Decides which swings are lucky.
var rng := RandomNumberGenerator.new()

var _player_position := Vector2.INF
var _inventory_full: bool = false
var _bonus := SkillBonus.new()


func _ready() -> void:
	Events.player_moved.connect(_on_player_moved)
	Events.mine_requested.connect(_on_mine_requested)
	Events.aim_changed.connect(_on_aim_changed)
	Events.inventory_changed.connect(_on_inventory_changed)
	Events.skill_changed.connect(_on_skill_changed)


func reach() -> float:
	return config.reach + _bonus.of(&"reach")


func damage() -> float:
	return (1.0 + _bonus.of(&"damage")) * pow(2.0, _bonus.of(&"damage_doubling"))


## The share of swings that are lucky, from 0 to 1.
func luck() -> float:
	return _bonus.of(&"luck")


func _on_skill_changed(skill: SkillData, owned: bool) -> void:
	_bonus.take(skill, owned)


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
		Events.mine_refused.emit(at)
	elif _in_reach(at):
		var lucky := rng.randf() < luck()
		Events.hit_requested.emit(at, damage() * (config.lucky_factor if lucky else 1.0))


func _on_aim_changed(at: Vector2) -> void:
	var can_mine := at.is_finite() and _player_position.is_finite() and not _inventory_full
	if can_mine and _in_reach(at) and not _cast(at).action.is_valid():
		Events.target_requested.emit(at)
	else:
		Events.target_requested.emit(Vector2.INF)


func _in_reach(at: Vector2) -> bool:
	return _player_position.distance_to(at) <= reach()


func _on_inventory_changed(_counts: Dictionary, used: int, capacity: int) -> void:
	_inventory_full = used >= capacity


func _cast(toward: Vector2) -> AimRay:
	var ray := AimRay.new(_player_position, toward, reach())
	Events.ray_obstructed.emit(ray)
	Events.ray_probed.emit(ray)
	return ray
