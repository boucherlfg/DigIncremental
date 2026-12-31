class_name Pickaxe
extends Node
## Decides which way the pickaxe reaches, and when a mine request becomes a swing.

@export var config: MiningConfig

var _player_position := Vector2.INF
var _cooldown_left: float = 0.0
var _inventory_full: bool = false


func _ready() -> void:
	Events.player_moved.connect(_on_player_moved)
	Events.mine_requested.connect(_on_mine_requested)
	Events.aim_changed.connect(_on_aim_changed)
	Events.inventory_changed.connect(_on_inventory_changed)
	Events.hit_landed.connect(_on_hit_landed)


func _physics_process(delta: float) -> void:
	if _cooldown_left > 0.0:
		_cooldown_left = maxf(_cooldown_left - delta, 0.0)
		_publish_charge()


func _on_player_moved(position: Vector2, _on_floor: bool) -> void:
	_player_position = position


## Whatever claims the ray reacts to the click; otherwise it is a swing at the tiles.
func _on_mine_requested(at: Vector2) -> void:
	if not _player_position.is_finite():
		return
	var ray := _cast(at)
	if ray.action.is_valid():
		ray.action.call()
	elif _cooldown_left == 0.0 and not _inventory_full:
		Events.hit_requested.emit(_player_position, _ray_end(at))


func _on_aim_changed(at: Vector2) -> void:
	var can_mine := at.is_finite() and _player_position.is_finite() and not _inventory_full
	if can_mine and not _cast(at).action.is_valid():
		Events.target_requested.emit(_player_position, _ray_end(at))
	else:
		Events.target_requested.emit(Vector2.ZERO, Vector2.ZERO)


func _on_inventory_changed(_counts: Dictionary, used: int, capacity: int) -> void:
	_inventory_full = used >= capacity


func _cast(toward: Vector2) -> AimRay:
	var ray := AimRay.new(_player_position, _ray_end(toward))
	Events.ray_obstructed.emit(ray)
	Events.ray_probed.emit(ray)
	return ray


## A ray toward the point, always as long as the reach, however near the point is.
func _ray_end(toward: Vector2) -> Vector2:
	return _player_position + _player_position.direction_to(toward) * config.reach


## Only a hit that lands starts the cooldown, so tapping empty air costs nothing.
func _on_hit_landed(_at: Vector2) -> void:
	_cooldown_left = config.hit_cooldown
	_publish_charge()


func _publish_charge() -> void:
	Events.cooldown_changed.emit(1.0 - _cooldown_left / config.hit_cooldown)
