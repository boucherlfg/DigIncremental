class_name AutoSeller
extends Node
## Times the sale of one carried block at a time: clicks move it along, and once
## auto-selling is bought so does the clock, wherever the character is.

@export var config: SaleConfig

var _carried: int = 0
var _waited: float = 0.0
var _automatic: bool = false
## What the skill tree takes off the time for one block.
var _faster: float = 0.0
## What the skill tree adds to the time one click takes off.
var _click_bonus: float = 0.0


func _ready() -> void:
	Events.inventory_changed.connect(_on_inventory_changed)
	Events.skill_changed.connect(_on_skill_changed)
	Events.sale_boost_requested.connect(_on_boost_requested)


func seconds_per_block() -> float:
	return maxf(config.seconds_per_block - _faster, config.min_seconds)


func click_seconds() -> float:
	return config.click_seconds + _click_bonus


func _process(delta: float) -> void:
	if _automatic:
		_advance(delta)


func _advance(seconds: float) -> void:
	if _carried == 0:
		return
	_waited += seconds
	# A hair of slack, because clicks of odd lengths do not add up exactly.
	while _carried > 0 and _waited >= seconds_per_block() - 0.001:
		_waited = maxf(_waited - seconds_per_block(), 0.0)
		Events.sell_requested.emit()
	Events.sale_progressed.emit(_waited / seconds_per_block())


## An empty bag starts the wait over, so that the next block takes the full time.
func _on_inventory_changed(_counts: Dictionary, used: int, _capacity: int) -> void:
	_carried = used
	if used == 0:
		_waited = 0.0
		Events.sale_progressed.emit(0.0)


func _on_skill_changed(skill: SkillData, level: int) -> void:
	if skill.id == &"sell_speed":
		_faster = skill.per_level * level
	elif skill.id == &"auto_sell":
		_automatic = level > 0
	elif skill.id == &"click_boost":
		_click_bonus = skill.per_level * level


## A click counts as that much time gone by.
func _on_boost_requested() -> void:
	_advance(click_seconds())
