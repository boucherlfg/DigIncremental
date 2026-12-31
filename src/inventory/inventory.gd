class_name Inventory
extends Node
## The blocks the character carries.

@export var config: InventoryConfig

var _counts: Dictionary[BlockType, int] = {}


func _ready() -> void:
	Events.block_mined.connect(_on_block_mined)
	Events.sell_requested.connect(_on_sell_requested)
	# Deferred so that listeners added after this node still get the initial state.
	_publish.call_deferred()


func used() -> int:
	var total := 0
	for count: int in _counts.values():
		total += count
	return total


func count_of(block: BlockType) -> int:
	return _counts.get(block, 0)


func _on_block_mined(block: BlockType) -> void:
	if used() < config.capacity:
		_counts[block] = count_of(block) + 1
		_publish()


func _on_sell_requested() -> void:
	if _counts.is_empty():
		return
	var sold := _counts.duplicate()
	_counts.clear()
	_publish()
	Events.blocks_sold.emit(sold)


func _publish() -> void:
	Events.inventory_changed.emit(_counts.duplicate(), used(), config.capacity)
