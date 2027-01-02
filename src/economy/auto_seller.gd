class_name AutoSeller
extends Node
## Times the sale of one carried block at a time: clicks move it along, and once
## auto-selling is bought so does the clock, wherever the character is.

@export var config: SaleConfig

var _carried: int = 0
## The block whose sale is under way, or null with nothing carried.
var _selling: BlockType
var _waited: float = 0.0
var _automatic: bool = false
## Holds what the skill tree takes off each sale and adds to each click.
var _bonus := SkillBonus.new()


func _ready() -> void:
	Events.inventory_changed.connect(_on_inventory_changed)
	Events.skill_changed.connect(_on_skill_changed)
	Events.sale_boost_requested.connect(_on_boost_requested)


## How long this block takes to sell, with the upgrades bought.
func seconds_for(block: BlockType) -> float:
	return maxf(block.sell_seconds - _bonus.of(&"sell_speed"), config.min_seconds)


func click_seconds() -> float:
	return config.click_seconds + _bonus.of(&"click_boost")


func _process(delta: float) -> void:
	if _automatic:
		_advance(delta)


func _advance(seconds: float) -> void:
	if _carried == 0:
		return
	_waited += seconds
	# A hair of slack, because clicks of odd lengths do not add up exactly.
	while _carried > 0 and _waited >= seconds_for(_selling) - 0.001:
		_waited = maxf(_waited - seconds_for(_selling), 0.0)
		Events.sell_requested.emit()
	Events.sale_progressed.emit(_waited / seconds_for(_selling) if _carried > 0 else 0.0)


## An empty bag starts the wait over, so that the next block takes the full time.
func _on_inventory_changed(counts: Dictionary, used: int, _capacity: int) -> void:
	_carried = used
	# The inventory sells the first kind it lists.
	_selling = counts.keys()[0] if used > 0 else null
	if used == 0:
		_waited = 0.0
		Events.sale_progressed.emit(0.0)


func _on_skill_changed(skill: SkillData, level: int) -> void:
	_bonus.take(skill, level)
	if skill.id == &"auto_sell":
		_automatic = level > 0


## A click counts as that much time gone by.
func _on_boost_requested() -> void:
	_advance(click_seconds())
