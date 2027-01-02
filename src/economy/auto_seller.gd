class_name AutoSeller
extends Node
## Times the sale of carried blocks, each kind on its own: clicking a kind moves its
## sale along, and once auto-selling is bought the clock moves the first one, or as
## many of the first as there are sellers, wherever the character is.

@export var config: SaleConfig

## How many of each kind are carried, in the order the inventory lists them.
var _carried: Dictionary = {}
## How far along the sale of each kind is, in seconds.
var _waited: Dictionary[BlockType, float] = {}
var _automatic: bool = false
## Holds what the skill tree takes off each sale and adds to each click.
var _bonus := SkillBonus.new()


func _ready() -> void:
	Events.inventory_changed.connect(_on_inventory_changed)
	Events.skill_changed.connect(_on_skill_changed)
	Events.sale_boost_requested.connect(_on_boost_requested)


## How long this block takes to sell, with the upgrades bought.
func seconds_for(block: BlockType) -> float:
	# Some upgrades take seconds off; the others halve what is left, for all
	# blocks or for this one.
	var halvings := _bonus.of(&"sell_halving") + _bonus.of(StringName("sell_halving_%s" % block.id))
	var seconds := (block.sell_seconds - _bonus.of(&"sell_speed")) / pow(2.0, halvings)
	return maxf(seconds, config.min_seconds)


func click_seconds() -> float:
	return config.click_seconds + _bonus.of(&"click_boost")


## How many kinds the clock sells at once.
func sellers() -> int:
	return 1 + roundi(_bonus.of(&"sellers"))


## How much faster than real time the clock sells.
func auto_speed() -> float:
	return pow(2.0, _bonus.of(&"auto_speed"))


func _process(delta: float) -> void:
	if _automatic:
		for block: BlockType in _carried.keys().slice(0, sellers()):
			_advance(block, delta * auto_speed())


func _advance(block: BlockType, seconds: float) -> void:
	if not _carried.has(block):
		return
	_waited[block] = _waited.get(block, 0.0) + seconds
	# A hair of slack, because clicks of odd lengths do not add up exactly.
	while _carried.has(block) and _waited[block] >= seconds_for(block) - 0.001:
		_waited[block] = maxf(_waited[block] - seconds_for(block), 0.0)
		Events.sell_requested.emit(block)
	if _carried.has(block):
		Events.sale_progressed.emit(block, _waited[block] / seconds_for(block))


## A kind that runs out starts over, so that its next block takes the full time.
func _on_inventory_changed(counts: Dictionary, _used: int, _capacity: int) -> void:
	_carried = counts
	for block: BlockType in _waited.keys():
		if not counts.has(block):
			_waited.erase(block)


func _on_skill_changed(skill: SkillData, owned: bool) -> void:
	_bonus.take(skill, owned)
	if skill.id == &"auto_sell":
		_automatic = owned


## A click counts as that much time gone by.
func _on_boost_requested(block: BlockType) -> void:
	_advance(block, click_seconds())
