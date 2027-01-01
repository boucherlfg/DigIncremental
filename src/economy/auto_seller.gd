class_name AutoSeller
extends Node
## Asks for one carried block to be sold at a steady rate, wherever the character is.

@export var config: SaleConfig

var _carried: int = 0
var _waited: float = 0.0


func _ready() -> void:
	Events.inventory_changed.connect(_on_inventory_changed)


func _process(delta: float) -> void:
	if _carried == 0:
		return
	_waited += delta
	while _carried > 0 and _waited >= config.seconds_per_block:
		_waited -= config.seconds_per_block
		Events.sell_requested.emit()
	Events.sale_progressed.emit(_waited / config.seconds_per_block)


## An empty bag starts the wait over, so that the next block takes the full time.
func _on_inventory_changed(_counts: Dictionary, used: int, _capacity: int) -> void:
	_carried = used
	if used == 0:
		_waited = 0.0
		Events.sale_progressed.emit(0.0)
