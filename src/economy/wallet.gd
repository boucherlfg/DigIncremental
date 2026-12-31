class_name Wallet
extends Node
## The money earned from selling blocks.

var money: int = 0


func _ready() -> void:
	Events.blocks_sold.connect(_on_blocks_sold)
	_publish.call_deferred()


func _on_blocks_sold(sold: Dictionary) -> void:
	for block: BlockType in sold:
		money += block.price * sold[block]
	_publish()


func _publish() -> void:
	Events.money_changed.emit(money)
