class_name BombSatchel
extends Node
## Holds the bombs: how many are ready, and what one does when it is thrown.

@export var config: BombConfig
@export var level: LevelConfig

var _bonus := SkillBonus.new()
var _ready_bombs: int = 0
var _total: int = 0
var _waited: float = 0.0
var _player := Vector2.INF
## From the character to where the player last pointed.
var _aim := Vector2.RIGHT


func _ready() -> void:
	Events.player_moved.connect(func(at: Vector2, _on_floor: bool) -> void: _player = at)
	Events.aim_changed.connect(_remember_aim)
	Events.mine_requested.connect(_remember_aim)
	Events.bomb_throw_requested.connect(_on_throw_requested)
	Events.skill_changed.connect(_on_skill_changed)


func ready_bombs() -> int:
	return _ready_bombs


## In pixels.
func radius() -> float:
	return (config.radius + _bonus.of(&"bomb_radius")) * level.tile_size


func damage() -> float:
	return config.damage + _bonus.of(&"bomb_damage")


func cooldown() -> float:
	return maxf(config.cooldown - _bonus.of(&"bomb_cooldown"), config.min_cooldown)


## Used bombs come back one at a time.
func _process(delta: float) -> void:
	if _ready_bombs >= _total:
		_waited = 0.0
		return
	_waited += delta
	if _waited >= cooldown():
		_waited -= cooldown()
		_ready_bombs += 1
		_publish()


func _remember_aim(at: Vector2) -> void:
	if at.is_finite() and _player.is_finite() and at != _player:
		_aim = at - _player


## Towards the point asked for, or the way last pointed when there is none.
func _on_throw_requested(at: Vector2) -> void:
	_remember_aim(at)
	if _ready_bombs == 0 or not _player.is_finite():
		return
	_ready_bombs -= 1
	_publish()
	Events.bomb_thrown.emit(_player, _aim.normalized(), radius(), damage())


## A bomb just bought is ready at once.
func _on_skill_changed(skill: SkillData, level_bought: int) -> void:
	_bonus.take(skill, level_bought)
	var total := roundi(_bonus.of(&"bombs"))
	if total != _total:
		_ready_bombs = clampi(_ready_bombs + total - _total, 0, total)
		_total = total
		_publish()


func _publish() -> void:
	Events.bombs_changed.emit(_ready_bombs, _total)
