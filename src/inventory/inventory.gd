class_name Inventory
extends Node
## The blocks the character carries.

@export var config: InventoryConfig

var _counts: Dictionary[BlockType, int] = {}
var _bonus := SkillBonus.new()


func _ready() -> void:
	Events.block_mined.connect(_on_block_mined)
	Events.sell_requested.connect(_on_sell_requested)
	Events.skill_changed.connect(_on_skill_changed)
	# Deferred so that listeners added after this node still get the initial state.
	_publish.call_deferred()


func capacity() -> int:
	return config.capacity + roundi(_bonus.of(&"bag"))


func used() -> int:
	var total := 0
	for count: int in _counts.values():
		total += count
	return total


func count_of(block: BlockType) -> int:
	return _counts.get(block, 0)


func _on_block_mined(block: BlockType) -> void:
	if used() < capacity():
		_counts[block] = count_of(block) + 1
		_publish()


func _on_sell_requested() -> void:
	if _counts.is_empty():
		return
	var block: BlockType = _counts.keys()[0]
	var sold: Dictionary[BlockType, int] = {block: 1}
	_counts[block] -= 1
	if _counts[block] == 0:
		_counts.erase(block)
	_publish()
	Events.blocks_sold.emit(sold)


func _on_skill_changed(skill: SkillData, owned: bool) -> void:
	_bonus.take(skill, owned)
	if skill.effect_name() == &"bag":
		_publish()


func _publish() -> void:
	Events.inventory_changed.emit(_counts.duplicate(), used(), capacity())
