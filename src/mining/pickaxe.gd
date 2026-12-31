class_name Pickaxe
extends Node
## Decides when a mine request becomes a hit: within reach and off cooldown.

@export var config: MiningConfig

var _miner_position := Vector2.INF
var _cooldown_left: float = 0.0


func _ready() -> void:
	Events.player_moved.connect(_on_player_moved)
	Events.mine_requested.connect(_on_mine_requested)
	Events.hit_landed.connect(_on_hit_landed)


func _physics_process(delta: float) -> void:
	_cooldown_left = maxf(_cooldown_left - delta, 0.0)


func _on_player_moved(position: Vector2) -> void:
	_miner_position = position


func _on_mine_requested(at: Vector2) -> void:
	if _cooldown_left == 0.0 and _miner_position.distance_to(at) <= config.reach:
		Events.hit_requested.emit(at, config.hit_diameter / 2)


## Only a hit that lands starts the cooldown, so tapping empty air costs nothing.
func _on_hit_landed(_at: Vector2) -> void:
	_cooldown_left = config.hit_cooldown
