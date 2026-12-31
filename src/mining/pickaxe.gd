class_name Pickaxe
extends Node
## Decides what the pickaxe can reach, and when a mine request becomes a hit.

@export var config: MiningConfig

var _player_position := Vector2.INF
var _cooldown_left: float = 0.0


func _ready() -> void:
	Events.player_moved.connect(_on_player_moved)
	Events.mine_requested.connect(_on_mine_requested)
	Events.aim_changed.connect(_on_aim_changed)
	Events.hit_landed.connect(_on_hit_landed)


func _physics_process(delta: float) -> void:
	if _cooldown_left > 0.0:
		_cooldown_left = maxf(_cooldown_left - delta, 0.0)
		_publish_charge()


func _on_player_moved(position: Vector2, _on_floor: bool) -> void:
	_player_position = position


func _on_mine_requested(at: Vector2) -> void:
	if _cooldown_left == 0.0 and _in_reach(at):
		Events.hit_requested.emit(at, config.hit_diameter / 2)


func _on_aim_changed(at: Vector2) -> void:
	if _in_reach(at):
		Events.target_requested.emit(at, config.hit_diameter / 2)
	else:
		Events.target_requested.emit(Vector2.ZERO, 0.0)


func _in_reach(at: Vector2) -> bool:
	return _player_position.distance_to(at) <= config.reach


## Only a hit that lands starts the cooldown, so tapping empty air costs nothing.
func _on_hit_landed(_at: Vector2) -> void:
	_cooldown_left = config.hit_cooldown
	_publish_charge()


func _publish_charge() -> void:
	Events.cooldown_changed.emit(1.0 - _cooldown_left / config.hit_cooldown)
